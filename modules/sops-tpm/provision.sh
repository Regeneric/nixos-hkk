#!/usr/bin/env bash
set -euo pipefail

umask 077

base="/nix/var/secrets"
image="$base/age.luks"
pending="$base/age.luks.pending"
source="$base/age.key"
protected="$base/age/age.key"
policy="@pcrlockPolicy@"
mapper="sops-age-provision"

die() {
    echo "$*" >&2
    exit 1
}

exec 9>/run/lock/hkk-sops-tpm.lock
flock 9

# Finalize an existing installation.
if [[ -e "$image" ]]; then
    cryptsetup isLuks "$image"

    [[ -e "$source" ]] || exit 0

    mountpoint -q "$base/age" || die "SOPS container is not mounted."

    # Finalize only after a successful automatic TPM unlock.
    [[ -f /run/hkk-sops-age-tpm-ok ]] || exit 0

    [[ "$(readlink -f /run/hkk-sops-age.key)" == "$protected" ]] \
        || die "SOPS is not using the protected identity."

    cmp "$source" "$protected"

    for secret in "$@"; do
        [[ -e "$secret" ]] || die "Missing SOPS secret: $secret"
    done

    rm -- "$source"
    sync -f "$base"

    echo "SOPS TPM migration finalized."
    exit 0
fi

# Provisioning already completed; reboot is required.
if [[ -e "$pending" ]]; then
    cryptsetup isLuks "$pending"
    exit 0
fi

[[ ! -e "$base/.age-tpm-enrolled" ]] \
    || die "Previously provisioned SOPS container is missing."

[[ -s "$source" ]] || die "Missing initial age identity."
[[ -s "$policy" ]] || die "Missing TPM PCR policy."

work="$(mktemp -d "$base/.age-provision.XXXXXX")"
runtime="$(mktemp -d /run/sops-tpm.XXXXXX)"

opened=false

cleanup() {
    rm -f "$runtime/password"

    if mountpoint -q "$runtime/mount"; then
        umount "$runtime/mount" || return 1
    fi

    if [[ "$opened" == true ]]; then
        cryptsetup close "$mapper" || return 1
    fi

    rm -rf -- "$runtime" "$work"
}

trap cleanup EXIT

mkdir "$runtime/mount"

while true; do
    password="$(systemd-ask-password --timeout=0 "SOPS LUKS recovery password:")"
    confirm="$(systemd-ask-password --timeout=0 "Repeat SOPS LUKS recovery password:")"

    if [[ -n "$password" && "$password" == "$confirm" ]]; then
        break
    fi

    echo "Passwords do not match or are empty." >&2
done

printf '%s' "$password" > "$runtime/password"
unset password confirm

truncate -s 64M "$work/age.luks"

cryptsetup luksFormat \
    --type luks2 \
    --batch-mode \
    --key-file "$runtime/password" \
    "$work/age.luks"

systemd-cryptenroll \
    --unlock-key-file="$runtime/password" \
    --tpm2-device=auto \
    --tpm2-pcrs= \
    --tpm2-pcrlock="$policy" \
    "$work/age.luks"

rm -f "$runtime/password"

@systemd@/lib/systemd/systemd-cryptsetup attach \
    "$mapper" "$work/age.luks" none \
    "tpm2-device=auto,tpm2-pcrlock=$policy,headless=yes,password-cache=no"

opened=true

mkfs.ext4 -q -L sops-age "/dev/mapper/$mapper"

mount "/dev/mapper/$mapper" "$runtime/mount"

install -m 0400 "$source" "$runtime/mount/age.key"
cmp "$source" "$runtime/mount/age.key"

umount "$runtime/mount"
cryptsetup close "$mapper"

opened=false

sync -f "$work/age.luks"

mv "$work/age.luks" "$pending"
sync -f "$base"

echo "SOPS TPM provisioning completed."
echo "The protected identity will be activated on next boot."
