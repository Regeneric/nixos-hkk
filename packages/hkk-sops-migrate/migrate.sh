#!/usr/bin/env bash
set -euo pipefail

umask 077

base="/nix/var/secrets"
source="$base/age.key"
image="$base/age.luks"
policy="@pcrlockPolicy@"
mapper="hkk-sops-migrate"

die() {
    echo "ERROR: $*" >&2
    exit 1
}

[[ $EUID -eq 0 ]] || die "Run as root."
[[ -s "$source" ]] || die "Missing age.key."
[[ -s "$policy" ]] || die "Missing TPM PCR policy."
[[ ! -e "$image" ]] || die "age.luks already exists."

exec 9>/run/lock/hkk-sops-migrate.lock
flock -n 9 || die "Migration already running."

[[ ! -e "$image" ]] || die "age.luks already exists."
[[ ! -e "/dev/mapper/$mapper" ]] || die "Mapper already exists."

work="$(mktemp -d "$base/.age-migrate.XXXXXX")"
volume="$work/age.luks"
target="$work/mount"

cleanup() {
    if mountpoint -q "$target"; then
        umount "$target" || return 1
    fi

    if cryptsetup status "$mapper" >/dev/null 2>&1; then
        cryptsetup close "$mapper" || return 1
    fi

    rm -f -- "$volume"
    rmdir "$target" "$work"
}

mkdir "$target"
trap cleanup EXIT

truncate -s 64M "$volume"

echo "Create the LUKS recovery password."

cryptsetup luksFormat --type luks2 "$volume"

echo "Enroll TPM2 using the LUKS recovery password."

systemd-cryptenroll \
    --tpm2-device=auto \
    --tpm2-pcrs= \
    --tpm2-pcrlock="$policy" \
    "$volume"

echo "Verify TPM2 unlock."

@systemd@/bin/systemd-cryptsetup attach \
    "$mapper" "$volume" none \
    "tpm2-device=auto,tpm2-pcrlock=$policy,headless=yes,password-cache=no"

mkfs.ext4 -q -L sops-age "/dev/mapper/$mapper"

mount "/dev/mapper/$mapper" "$target"

install -m 0400 "$source" "$target/age.key"
cmp "$source" "$target/age.key"

umount "$target"
cryptsetup close "$mapper"

sync -f "$volume"
ln -T "$volume" "$image"
sync -f "$base"

echo "Migration completed successfully."
echo "Original age.key has been preserved."
echo "Enable hkk.sops.tpm.enable and reboot."
