#!/bin/bash

set -euo pipefail

# Locate the manifest relative to this script.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PACKAGE_FILE="${SCRIPT_DIR}/ports.txt"

PORT="/opt/local/bin/port"

# Verify prerequisites.
if [[ ! -x "$PORT" ]]; then
    echo "Error: MacPorts executable not found: $PORT" >&2
    exit 1
fi

if [[ ! -f "$PACKAGE_FILE" ]]; then
    echo "Error: Package manifest not found: $PACKAGE_FILE" >&2
    exit 1
fi

# Read the package manifest.
declare -a packages=()

while IFS= read -r line || [[ -n "$line" ]]; do

    # Ignore empty lines and full-line comments.
    [[ -z "$line" || "$line" =~ ^[[:space:]]*# ]] && continue

    packages+=("$line")

done < "$PACKAGE_FILE"

if [[ ${#packages[@]} -eq 0 ]]; then
    echo "No packages found."
    exit 0
fi

echo "Packages to install:"
printf '  %s\n' "${packages[@]}"

echo
echo "Installing ${#packages[@]} MacPorts packages..."

# non-interactive mode from -N flag
sudo "$PORT" -N install "${packages[@]}"

echo
echo "Installation completed."
