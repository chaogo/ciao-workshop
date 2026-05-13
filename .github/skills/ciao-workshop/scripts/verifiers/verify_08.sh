#!/usr/bin/env bash
# Challenge 08 — Doc generation.
# Structural check only; quality grading is via rubric in the challenge file.
set -euo pipefail

DOC="${WORKSHOP_OUT_DIR:-out}/08-doc.md"

if [[ ! -f "$DOC" ]]; then
  echo "fail: doc not found at $DOC"
  exit 1
fi

for section in "Purpose" "Inputs" "Outputs" "Paragraphs"; do
  if ! grep -qiE "^#+\s+$section" "$DOC"; then
    echo "fail: missing section '$section' in $DOC"
    exit 1
  fi
done

echo "pass"
