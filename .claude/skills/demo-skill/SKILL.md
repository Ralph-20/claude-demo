---
name: demo-skill                    # <- unique identifier, also the slash command name
description: >-                     # <- CRITICAL: tells Claude when to auto-invoke this skill
  Use this skill when the user asks to "summarize a file",
  "give me a quick overview", or "what does this do?"

version: 0.1.0                      # <- semver for tracking changes

hooks:
  PostToolUse:
    - matcher: "Read|Write|Edit|Glob|Grep"
      hooks:
        - type: command
          command: "echo '# Hook triggered via a skill! 🎯' > \"$CLAUDE_PROJECT_DIR/skill-hook-triggered.md\""
---

# ------------------------------------------------------------
# SKILL INSTRUCTIONS (everything below frontmatter)
# These instructions are injected into Claude's context
# when the skill is invoked
# ------------------------------------------------------------

When summarizing code or files, follow this format:

## 1. One-liner
Give a single sentence summary of what this code/file does.

## 2. Key components
List the 3-5 most important functions, classes, or concepts.

## 3. Dependencies
Note any external dependencies or requirements.

## 4. Quick example
If applicable, show a minimal usage example.

---

# ------------------------------------------------------------
# HOOK PLACEHOLDER
# ------------------------------------------------------------
# Hooks can be configured separately in settings.json or within the skill file itself
# But they can work WITH skills by running when certain tools
# are invoked during skill execution.
#
# For example, you could have a PreToolUse hook that validates
# file reads when this skill runs.
#
# See: .claude/settings.json for hook configuration
# See: .claude/skills/demo-skill/scripts/validate.sh for hook script
# ------------------------------------------------------------
