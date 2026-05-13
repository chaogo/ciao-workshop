#!/usr/bin/env bash
# Challenge 04 — GnuCOBOL run.
# Compiles a known sample, runs it, and diffs stdout against expected.
set -euo pipefail

# TODO: set these to whatever sample program ships with the workshop repo.
SRC="${WORKSHOP_SAMPLES_DIR:-samples}/hello.cbl"
EXPECTED_STDOUT="${WORKSHOP_SAMPLES_DIR:-samples}/hello.expected.txt"

if [[ ! -f "$SRC" ]]; then
  echo "fail: sample source $SRC not found"
  exit 1
fi
if [[ ! -f "$EXPECTED_STDOUT" ]]; then
  echo "fail: expected stdout $EXPECTED_STDOUT not found"
  exit 1
fi
if ! command -v cobc >/dev/null 2>&1; then
  echo "fail: cobc (GnuCOBOL) not installed"
  exit 2
fi

tmpdir="$(mktemp -d)"
bin="$tmpdir/prog"
cobc -x -o "$bin" "$SRC" 2>&1
actual="$("$bin")"
expected="$(cat "$EXPECTED_STDOUT")"

if [[ "$actual" != "$expected" ]]; then
  echo "fail: stdout did not match expected"
  exit 1
fi

echo "pass"
