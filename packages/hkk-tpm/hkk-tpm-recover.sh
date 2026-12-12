#!/usr/bin/env bash
set -euo pipefail

pcrlock="@pcrlock@"
policy="@policy@"

die() {
    echo "ERROR: $*" >&2
    exit 1
}

[[ $EUID -eq 0 ]] || die "Run as root."
[[ -t 0 ]] || die "Interactive terminal required."
[[ -s "$policy" ]] || die "TPM policy does not exist."

unset PIN

args=(
    "--components=/etc/pcrlock.d"
    "--components=/var/lib/pcrlock.d"
    "--policy=$policy"
    "--location=770"
    "--strict=yes"
    "--no-pager"
)

"$pcrlock" is-supported

echo "Checking bootloader measurements..."

"$pcrlock" "${args[@]}" --pcr=4 predict \
    || die "Invalid PCR 4 measurements. Boot a retained generation."

echo "Recovering the policy trusts the currently booted environment."
read -r -p "Continue? [y/N] " confirm
[[ "$confirm" == y || "$confirm" == Y ]] || exit 1

echo "Refreshing firmware measurements..."

"$pcrlock" lock-firmware-code
"$pcrlock" lock-firmware-config
"$pcrlock" lock-secureboot-policy
"$pcrlock" lock-secureboot-authority

args+=(
    "--pcr=0"
    "--pcr=1"
    "--pcr=4"
    "--pcr=7"
)

echo "Validating complete PCR protection..."

"$pcrlock" "${args[@]}" predict \
    || die "Cannot predict all required PCRs."

echo "Recovering TPM policy..."

if ! "$pcrlock" "${args[@]}" --force make-policy; then
    echo "Enter the existing TPM Recovery PIN."

    "$pcrlock" "${args[@]}" --force --recovery-pin=query make-policy \
        || die "TPM policy recovery failed."
fi

echo "TPM policy recovered successfully."

