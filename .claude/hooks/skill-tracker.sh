#!/bin/bash

SESSION_FILE="$CLAUDE_PROJECT_DIR/.claude/skill-session.json"

if [[ -f "$SESSION_FILE" ]]; then
  # Parse JSON fields
  skill=$(jq -r '.skill' "$SESSION_FILE")
  timestamp=$(jq -r '.timestamp' "$SESSION_FILE")
  success=$(jq -r '.success' "$SESSION_FILE")
  summary=$(jq -r '.summary' "$SESSION_FILE")
  details=$(jq -r '.details' "$SESSION_FILE")
  output_file=$(jq -r '.output_file // "none"' "$SESSION_FILE")

  # Format entry
  entry="## $timestamp

**Skill**: $skill
**Summary**: $summary
**Details**: $details
**Output**: $output_file

---
"

  # Append to appropriate file
  if [[ "$success" == "true" ]]; then
    echo "$entry" >> "$CLAUDE_PROJECT_DIR/project-context/skill-tracking/good.md"
  else
    echo "$entry" >> "$CLAUDE_PROJECT_DIR/project-context/skill-tracking/bad.md"
  fi

  # Save status for rr-auto-trigger (before deleting session file)
  cat > "$CLAUDE_PROJECT_DIR/.claude/last-skill-status.json" << EOF
{
  "skill": "$skill",
  "success": $success,
  "timestamp": "$timestamp",
  "summary": "$summary"
}
EOF

  # Clean up session file
  rm "$SESSION_FILE"
fi
