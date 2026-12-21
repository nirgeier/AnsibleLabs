#!/bin/bash
# run-all-demos.sh - run every lab _demo.sh and report PASS/FAIL per lab.
#
# Usage:
#   bash _utils/run-all-demos.sh                # all labs, in order
#   bash _utils/run-all-demos.sh 009-roles 017* # only matching lab folders
#
# Environment:
#   SSH_PORT_1/2/3   Host SSH ports for the lab servers (default 3101/3102/3103,
#                    overridable - set them to 3001/3002/3003 on a free machine)
#   DEMO_TIMEOUT     Seconds allowed per lab demo (default 900)
#
# Logs are written to runtime/test-logs/<lab>.log. The runner keeps going
# after a failure and exits non-zero if any lab failed.

set -uo pipefail

ROOT_FOLDER=$(git rev-parse --show-toplevel 2>/dev/null)
if [ -z "$ROOT_FOLDER" ]; then
  ROOT_FOLDER=$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)
fi
cd "$ROOT_FOLDER" || exit 1

export SSH_PORT_1="${SSH_PORT_1:-3101}"
export SSH_PORT_2="${SSH_PORT_2:-3102}"
export SSH_PORT_3="${SSH_PORT_3:-3103}"
TIMEOUT="${DEMO_TIMEOUT:-900}"

LOG_DIR="$ROOT_FOLDER/runtime/test-logs"
mkdir -p "$LOG_DIR"

# Lab selection: all Labs/* with a _demo.sh, or only the patterns given
LABS=()
if [ $# -gt 0 ]; then
  for pat in "$@"; do
    for d in Labs/${pat}; do
      [ -d "$d" ] && [ -f "$d/_demo.sh" ] && LABS+=("$d")
    done
  done
else
  for d in Labs/*/; do
    [ -f "${d}_demo.sh" ] && LABS+=("${d%/}")
  done
fi

if [ ${#LABS[@]} -eq 0 ]; then
  echo "No labs matched." >&2
  exit 2
fi

echo "Running ${#LABS[@]} lab demo(s) - timeout ${TIMEOUT}s each, logs in $LOG_DIR"
echo "SSH host ports: $SSH_PORT_1 $SSH_PORT_2 $SSH_PORT_3"
echo ""

PASS_LIST=()
FAIL_LIST=()

for lab in "${LABS[@]}"; do
  name=$(basename "$lab")
  log="$LOG_DIR/${name}.log"
  start=$(date +%s)
  echo "=== $name ==="
  # perl alarm = portable timeout (macOS has no GNU timeout by default)
  perl -e 'alarm shift; exec @ARGV' "$TIMEOUT" bash "$lab/_demo.sh" >"$log" 2>&1
  rc=$?
  dur=$(( $(date +%s) - start ))
  if [ $rc -eq 0 ]; then
    echo "PASS $name (${dur}s) - log: $log"
    PASS_LIST+=("$name")
  else
    echo "FAIL $name (${dur}s, exit $rc) - log: $log"
    echo "--- last 25 lines of $log ---"
    tail -25 "$log"
    echo "--- end of log tail ---"
    FAIL_LIST+=("$name")
  fi
  echo ""
done

echo "=================================================================="
echo "RESULTS: ${#PASS_LIST[@]} passed, ${#FAIL_LIST[@]} failed (of ${#LABS[@]})"
for name in "${PASS_LIST[@]:-}"; do [ -n "$name" ] && echo "  PASS $name"; done
for name in "${FAIL_LIST[@]:-}"; do [ -n "$name" ] && echo "  FAIL $name"; done
echo "=================================================================="

[ ${#FAIL_LIST[@]} -eq 0 ]
