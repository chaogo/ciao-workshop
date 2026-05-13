#!/usr/bin/env bash
# Challenge 05 — Test drivers.
# Checks that the generated driver compiles under GnuCOBOL.
set -euo pipefail

DRIVER="${WORKSHOP_OUT_DIR:-out}/05-driver.cbl"

if [[ ! -f "$DRIVER" ]]; then
  echo "fail: driver not found at $DRIVER"
  exit 1
fi

if ! command -v cobc >/dev/null 2>&1; then
  echo "fail: cobc (GnuCOBOL) not installed — cannot verify compilation"
  exit 2
fi

tmpbin="$(mktemp -d)/driver"
if ! cobc -x -o "$tmpbin" "$DRIVER" 2>&1; then
  echo "fail: driver did not compile"
  exit 1
fi

echo "pass"
