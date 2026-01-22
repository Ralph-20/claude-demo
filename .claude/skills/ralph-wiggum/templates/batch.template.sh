#!/bin/bash
#
# {project_title} - Batch Runner (Ralph Wiggum Pattern)
#
# Executes tasks one-per-session until all complete.
#
# Usage:
#   ./batch.sh           # Run until all tasks complete
#   ./batch.sh 3         # Run exactly 3 sessions
#   ./batch.sh --once    # Run 1 session only
#

set -e

# Configuration
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$SCRIPT_DIR"
PRD_FILE="$PROJECT_DIR/prd.md"
LOG_DIR="$PROJECT_DIR/logs/$(date +%Y-%m-%d)"
CLAUDE_CMD="claude --dangerously-skip-permissions"

# Parse args
MAX_SESSIONS="${1:--1}"  # -1 = unlimited
if [ "$MAX_SESSIONS" = "--once" ]; then
  MAX_SESSIONS=1
fi

# Create log directory
mkdir -p "$LOG_DIR"

echo "=== {project_title} Runner ==="
echo "Date: $(date)"
echo "PRD: $PRD_FILE"
echo "Logs: $LOG_DIR"
echo "Max sessions: $MAX_SESSIONS (-1 = until done)"
echo ""

# Count pending tasks (only task queue items, not template checkboxes)
count_pending() {
  grep -c '^\- \[ \] \*\*Task' "$PRD_FILE" 2>/dev/null || echo 0
}

# Track results
SESSION=0
SUCCESS=0
CONSECUTIVE_FAILURES=0

while true; do
  # Check if tasks remain
  PENDING=$(count_pending)
  if [ "$PENDING" -eq 0 ]; then
    echo "No pending tasks remaining. All done!"
    break
  fi

  # Check session limit
  if [ "$MAX_SESSIONS" -ne -1 ] && [ "$SESSION" -ge "$MAX_SESSIONS" ]; then
    echo "Reached max sessions ($MAX_SESSIONS)."
    break
  fi

  SESSION=$((SESSION + 1))
  LOG_FILE="$LOG_DIR/session-$SESSION.log"

  echo "[$SESSION] Starting session ($PENDING tasks pending)"
  echo "  Log: $LOG_FILE"

  # Change to project root for Claude context
  cd "$PROJECT_DIR/../.."

  PROMPT="Read ralph-projects/{project_name}/instructions.md and execute. Pick first unchecked task from prd.md, implement it, TEST IT, update all tracking files, then exit. Do not ask questions - proceed automatically. Be detail-oriented and test thoroughly before marking complete."

  if $CLAUDE_CMD --print -p "$PROMPT" > "$LOG_FILE" 2>&1; then
    echo "  Status: SUCCESS"
    SUCCESS=$((SUCCESS + 1))
    CONSECUTIVE_FAILURES=0
  else
    EXIT_CODE=$?
    echo "  Status: FAILED (exit code $EXIT_CODE, see log)"
    CONSECUTIVE_FAILURES=$((CONSECUTIVE_FAILURES + 1))

    # If 3 consecutive failures, abort
    if [ "$CONSECUTIVE_FAILURES" -ge 3 ]; then
      echo ""
      echo "3 consecutive failures - aborting batch."
      echo "Check logs at: $LOG_DIR"
      echo "Last log: $LOG_FILE"
      break
    fi
  fi

  echo ""

  # Delay between sessions
  sleep 5
done

echo "=== Batch Complete ==="
echo "Sessions run: $SESSION"
echo "Successful: $SUCCESS"
echo "Failed: $((SESSION - SUCCESS))"
echo ""
echo "Results:"
echo "  - PRD: $PRD_FILE"
echo "  - Summary: $PROJECT_DIR/running-summary.md"
echo "  - Logs: $LOG_DIR"
