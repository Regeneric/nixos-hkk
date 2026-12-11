#!/usr/bin/env bash
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Run as root."; exit 1; }

mode="${1:-firmware}"

case "$mode" in
    config)
        excluded=(1 3)
        operations=(unlock-firmware-config)
        ;;
    firmware)
        excluded=(0 1 2 3)
        operations=(unlock-firmware-code unlock-firmware-config)
        ;;
    secureboot)
        excluded=(7)
        operations=(unlock-secureboot-policy unlock-secureboot-authority)
        ;;
    *)
        echo "Usage: $0 [config|firmware|secureboot]" >&2
        exit 1
        ;;
esac

pcrs=( @pcrArgs@ )
args=()

for arg in "${pcrs[@]}"; do
    skip=false

    for pcr in "${excluded[@]}"; do
        if [[ "$arg" == "--pcr=$pcr" ]]; then
            skip=true
            break
        fi
    done

    if [[ "$skip" == false ]]; then
        args+=("$arg")
    fi
done

if (( ${#args[@]} == 0 )); then
    echo "Refusing to remove all PCR protection." >&2
    exit 1
fi

for operation in "${operations[@]}"; do
    @pcrlock@ "$operation"
done

@pcrlock@ @policyArgs@ "${args[@]}" make-policy

echo "TPM prepared for $mode changes."
echo "Reboot after completing the changes."
