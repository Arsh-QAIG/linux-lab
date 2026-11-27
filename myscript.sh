#!/usr/bin/env bash

# Simple data summary script for the linux-lab workspace.
# It reads the sample data file, reports a few useful totals,
# and optionally prints the secret note if present.

set -u

DATA_FILE="${1:-/home/arsh/Documents/linux-lab/data.txt}"
SECRET_FILE="${2:-/home/arsh/Documents/linux-lab/secret.txt}"

if [[ ! -f "$DATA_FILE" ]]; then
    printf 'Data file not found: %s\n' "$DATA_FILE" >&2
    exit 1
fi

TOTAL_ROWS=$(wc -l < "$DATA_FILE")
UNIQUE_ITEMS=$(cut -d' ' -f1 "$DATA_FILE" | sort -u | wc -l)
TOTAL_QUANTITY=$(awk '{sum += $2} END {print sum + 0}' "$DATA_FILE")
LARGEST_ITEM=$(awk '{if ($2 > max) {max = $2; name = $1}} END {printf "%s (%s)", name, max}' "$DATA_FILE")

printf '== Data Summary ==\n'
printf 'Rows: %s\n' "$TOTAL_ROWS"
printf 'Unique items: %s\n' "$UNIQUE_ITEMS"
printf 'Total quantity: %s\n' "$TOTAL_QUANTITY"
printf 'Largest item: %s\n' "$LARGEST_ITEM"
printf '\n'

if [[ -f "$SECRET_FILE" && -r "$SECRET_FILE" ]]; then
    printf 'Secret note: %s\n' "$(tr -d '\n' < "$SECRET_FILE")"
else
    printf 'Secret note: unavailable\n'
fi
