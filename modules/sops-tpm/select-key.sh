#!/usr/bin/env bash
set -euo pipefail

umask 077

die() {
    echo "$*" >&2
    exit 1
}

case "${1:-}" in
    mount)
        base="/sysroot/nix/var/secrets"
        image="$base/age.luks"
        pending="$base/age.luks.pending"
        policy="/sysroot@pcrlockPolicy@"
        target="$base/age"

        rm -f /run/hkk-sops-age-tpm-ok

        if [[ ! -e "$image" && -e "$pending" ]]; then
            mv "$pending" "$image"
            sync -f "$base"
        fi

        if [[ ! -e "$image" ]]; then
            [[ ! -e "$base/.age-tpm-enrolled" ]] \
                || die "Previously provisioned SOPS container is missing."

            [[ -s "$base/age.key" ]] \
                || die "Missing initial age identity."

            exit 0
        fi

        mkdir -p "$target"
	chmod 0700 "$target"

        options="tpm2-device=auto,tpm2-pcrlock=$policy,password-cache=no"

        if @initrdSystemd@/lib/systemd/systemd-cryptsetup attach \
            sops-age "$image" none "$options,headless=yes"
        then
            tpm=true
        else
            echo "TPM unlock failed. Recovery password required."

            @initrdSystemd@/lib/systemd/systemd-cryptsetup attach \
                sops-age "$image" none "$options"

            tpm=false
        fi

        mount -t ext4 -o ro,nosuid,nodev,noexec \
            /dev/mapper/sops-age "$target"

        [[ -s "$target/age.key" ]] \
            || die "Protected age identity is missing."

        touch "$base/.age-tpm-enrolled"
        sync -f "$base"

        if [[ "$tpm" == true ]]; then
            touch /run/hkk-sops-age-tpm-ok
        fi
        ;;

    select)
        base="/nix/var/secrets"
        target="/run/hkk-sops-age.key"

        rm -f "$target"

        if [[ -e "$base/age.luks" ]]; then
            mountpoint -q "$base/age" \
                || die "SOPS TPM container is not mounted."

            source="$base/age/age.key"
        else
            [[ ! -e "$base/.age-tpm-enrolled" ]] \
                || die "Previously provisioned SOPS container is missing."

            source="$base/age.key"
        fi

        [[ -s "$source" ]] || die "SOPS age identity is missing."

        ln -s "$source" "$target"
        ;;

    *)
        die "Usage: $0 mount|select"
        ;;
esac
