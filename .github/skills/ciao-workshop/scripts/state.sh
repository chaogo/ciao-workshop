#!/usr/bin/env bash
# Read/write .workshop-state.json in the workspace root.
# Usage:
#   state.sh init
#   state.sh get
#   state.sh set-active <id>
#   state.sh clear-active
#   state.sh complete <id>
#   state.sh hint-used <id>
#   state.sh count
set -euo pipefail

STATE_FILE="${WORKSHOP_STATE_FILE:-.workshop-state.json}"

require_jq() {
  if ! command -v jq >/dev/null 2>&1; then
    echo "error: jq is required but not installed. Install with: brew install jq" >&2
    exit 2
  fi
}

ensure_file() {
  if [[ ! -f "$STATE_FILE" ]]; then
    printf '%s\n' '{"active_id":null,"completed_ids":[],"hints_used":{}}' > "$STATE_FILE"
  fi
}

cmd="${1:-}"
shift || true

case "$cmd" in
  init)
    require_jq
    ensure_file
    cat "$STATE_FILE"
    ;;
  get)
    require_jq
    ensure_file
    cat "$STATE_FILE"
    ;;
  set-active)
    require_jq
    ensure_file
    id="${1:?usage: set-active <id>}"
    tmp="$(mktemp)"
    jq --arg id "$id" '.active_id = $id' "$STATE_FILE" > "$tmp" && mv "$tmp" "$STATE_FILE"
    cat "$STATE_FILE"
    ;;
  clear-active)
    require_jq
    ensure_file
    tmp="$(mktemp)"
    jq '.active_id = null' "$STATE_FILE" > "$tmp" && mv "$tmp" "$STATE_FILE"
    cat "$STATE_FILE"
    ;;
  complete)
    require_jq
    ensure_file
    id="${1:?usage: complete <id>}"
    tmp="$(mktemp)"
    jq --arg id "$id" '
      .completed_ids = (.completed_ids + [$id] | unique)
      | if .active_id == $id then .active_id = null else . end
    ' "$STATE_FILE" > "$tmp" && mv "$tmp" "$STATE_FILE"
    cat "$STATE_FILE"
    ;;
  hint-used)
    require_jq
    ensure_file
    id="${1:?usage: hint-used <id>}"
    tmp="$(mktemp)"
    jq --arg id "$id" '
      .hints_used[$id] = ((.hints_used[$id] // 0) + 1)
    ' "$STATE_FILE" > "$tmp" && mv "$tmp" "$STATE_FILE"
    cat "$STATE_FILE"
    ;;
  count)
    require_jq
    ensure_file
    jq '.completed_ids | length' "$STATE_FILE"
    ;;
  *)
    echo "usage: $0 {init|get|set-active <id>|clear-active|complete <id>|hint-used <id>|count}" >&2
    exit 1
    ;;
esac
