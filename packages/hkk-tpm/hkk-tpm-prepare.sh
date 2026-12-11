#!/usr/bin/env bash
set -euo pipefail

[[ $EUID -eq 0 ]] || { echo "Run as root."; exit 1; }

@pcrlock@ unlock-firmware-config

@pcrlock@ @policyArgs@ @preparePcrArgs@ make-policy

echo "TPM prepared for UEFI configuration changes."
echo "Full PCR protection will be restored on next boot."
