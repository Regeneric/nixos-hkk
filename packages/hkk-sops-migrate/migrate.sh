#!/usr/bin/env bash
set -euo pipefail

umask 077

base="/nix/var/secrets"
source="$base/age.key"
image="$base/age.luks"
policy="@pcrlockPolicy@"
pcrlock="@systemd@/lib/systemd/systemd-pcrlock"
cryptsetup_systemd="@systemd@/bin/systemd-cryptsetup"
mapper="hkk-sops-migrate"

reset_policy=false

die() {
    echo "ERROR: $*" >&2
    exit 1
}

case "${1:-}" in
    "")
        ;;
    --reset-policy)
        reset_policy=true
        ;;
    *)
        die "Usage: hkk-sops-migrate [--reset-policy]"
        ;;
esac

[[ $# -le 1 ]] || die "Too many arguments."
[[ $EUID -eq 0 ]] || die "Run as root."
[[ -t 0 ]] || die "Run from an interactive terminal."
[[ -s "$source" ]] || die "Missing age.key."

unset PIN PASSWORD

exec 9>/run/lock/hkk-sops-migrate.lock
flock -n 9 || die "Migration already running."

systemd-analyze condition \
    'ConditionSecurity=uefi-secureboot' >/dev/null \
    || die "Secure Boot is not enabled."

"$pcrlock" is-supported \
    || die "TPM does not support PCR locking."

[[ -d /etc/pcrlock.d ]] \
    || die "Measured Boot components are missing."

[[ ! -e "/dev/mapper/$mapper" ]] \
    || die "Migration mapper already exists."

[[ ! -e /dev/mapper/sops-age ]] \
    || die "Disable SOPS TPM protection and reboot before migration."

existing=false

if [[ -e "$image" ]]; then
    cryptsetup isLuks "$image" \
        || die "Existing age.luks is invalid."

    echo "Verify existing LUKS recovery password."

    cryptsetup open \
        --test-passphrase \
        --key-slot 0 \
        "$image"

    existing=true
fi

policy_args=(
    "--components=/etc/pcrlock.d"
    "--components=/var/lib/pcrlock.d"
    "--policy=$policy"
    "--location=770"
    "--pcr=0"
    "--pcr=1"
    "--pcr=4"
    "--pcr=7"
    "--strict=yes"
)

# Prepare measurements for a new policy.
if [[ ! -s "$policy" || "$reset_policy" == true ]]; then
    echo "Preparing TPM measurements."

    "$pcrlock" lock-firmware-code
    "$pcrlock" lock-firmware-config
    "$pcrlock" lock-secureboot-policy
    "$pcrlock" lock-secureboot-authority
fi

# Verify that all required PCRs can be predicted.
"$pcrlock" "${policy_args[@]}" predict

# Explicit policy reset.
if [[ "$reset_policy" == true && -s "$policy" ]]; then
    echo "WARNING: Resetting the policy invalidates its TPM enrollments."
    echo "Ensure no other volumes depend on this policy."
    read -r -p "Type RESET to continue: " confirmation

    [[ "$confirmation" == RESET ]] || die "Cancelled."

    "$pcrlock" --policy="$policy" remove-policy
fi

# Initialize or update the TPM policy.
if [[ ! -s "$policy" ]]; then
    echo "Set your TPM Recovery PIN."

    "$pcrlock" "${policy_args[@]}" \
        --recovery-pin=query make-policy
else
    echo "Verifying existing TPM policy."

    if ! "$pcrlock" "${policy_args[@]}" \
        --force make-policy
    then
        echo "Automatic policy update failed."
        echo "Enter your existing TPM Recovery PIN."

        "$pcrlock" "${policy_args[@]}" \
            --force --recovery-pin=query make-policy \
            || die "Policy recovery failed. Consider --reset-policy."
    fi
fi

[[ -s "$policy" ]] || die "TPM policy is missing."

# Temporary migration workspace.
work="$(mktemp -d "$base/.age-migrate.XXXXXX")"
target="$work/mount"

cleanup() {
    if mountpoint -q "$target"; then
        umount "$target" || return 1
    fi

    if cryptsetup status "$mapper" >/dev/null 2>&1; then
        cryptsetup close "$mapper" || return 1
    fi

    rm -f -- "$work/age.luks"
    rmdir "$target" "$work"
}

mkdir "$target"
trap cleanup EXIT

# Create or reuse the LUKS container.
if [[ "$existing" == true ]]; then
    volume="$image"
else
    volume="$work/age.luks"

    truncate -s 64M "$volume"

    echo "Set your LUKS recovery password."

    cryptsetup luksFormat --type luks2 "$volume"
fi

# Enroll TPM and replace previous TPM enrollments.
echo "Enrolling TPM2."

systemd-cryptenroll \
    --wipe-slot=tpm2 \
    --tpm2-device=auto \
    --tpm2-pcrs= \
    --tpm2-pcrlock="$policy" \
    "$volume"

# Unlock using TPM only.
unlock_tpm() {
    "$cryptsetup_systemd" attach \
        "$mapper" "$volume" none \
        "tpm2-device=auto,tpm2-pcrlock=$policy,headless=yes,password-cache=no"
}

echo "Verifying automatic TPM unlock."

unlock_tpm

# Initialize filesystem only for a new container.
if [[ "$existing" == false ]]; then
    mkfs.ext4 -q -L sops-age "/dev/mapper/$mapper"

    mount "/dev/mapper/$mapper" "$target"

    install -m 0400 "$source" "$target/age.key"
    cmp "$source" "$target/age.key"

    sync -f "$target"
    umount "$target"
    cryptsetup close "$mapper"

    unlock_tpm
fi

# Verify the protected identity after TPM unlock.
mount -t ext4 -o ro,nosuid,nodev,noexec \
    "/dev/mapper/$mapper" "$target"

cmp "$source" "$target/age.key"

umount "$target"
cryptsetup close "$mapper"

sync -f "$volume"

# Publish the new container.
if [[ "$existing" == false ]]; then
    ln -T "$volume" "$image"
    sync -f "$base"
fi

echo
echo "Migration completed successfully."
echo "TPM policy: OK"
echo "TPM enrollment: OK"
echo "Automatic TPM unlock: OK"
echo "Protected age identity: OK"
echo "Original age.key preserved."
echo "Enable SOPS TPM protection and reboot."
