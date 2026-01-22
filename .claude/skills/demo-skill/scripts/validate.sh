#!/bin/bash
# ============================================================
# validate.sh - Example hook script for PreToolUse event
# ============================================================
# This script is called BEFORE Claude executes a tool (like Read/Write)
# It receives JSON input via stdin and can approve/deny the action
# ============================================================

set -euo pipefail  # <- fail fast on errors

# ------------------------------------------------------------
# STEP 1: Read JSON input from stdin
# ------------------------------------------------------------
# Claude passes context as JSON including:
#   - session_id: current session identifier
#   - tool_name: which tool is being called (Read, Write, Bash, etc)
#   - tool_input: the arguments to the tool
#   - cwd: current working directory
#   - hook_event_name: "PreToolUse" or "PostToolUse"
# ------------------------------------------------------------
input=$(cat)

# ------------------------------------------------------------
# STEP 2: Extract fields using jq
# ------------------------------------------------------------
tool_name=$(echo "$input" | jq -r '.tool_name')
# tool_input=$(echo "$input" | jq -r '.tool_input')  # <- uncomment to inspect args

# ------------------------------------------------------------
# STEP 3: Your validation logic here
# ------------------------------------------------------------
# Example: block writes to sensitive paths

# Check if this is a Write or Edit operation
if [[ "$tool_name" == "Write" || "$tool_name" == "Edit" ]]; then
    file_path=$(echo "$input" | jq -r '.tool_input.file_path // empty')

    # Block writes to /etc or other sensitive dirs
    if [[ "$file_path" == /etc/* || "$file_path" == /sys/* ]]; then
        # ----------------------------------------------------
        # DENY: exit code 2 + JSON to stderr = block the tool
        # ----------------------------------------------------
        echo '{"decision": "deny", "reason": "Cannot write to system directories"}' >&2
        exit 2
    fi
fi

# ------------------------------------------------------------
# STEP 4: Approve by default
# ------------------------------------------------------------
# Exit 0 = allow the tool to proceed
# No output needed for approval
# ------------------------------------------------------------
exit 0
