# Hooks Configuration Explained

The hook is configured in `.claude/settings.json`. Here's a breakdown:

```jsonc
{
  // ============================================================
  // settings.json - Project-level Claude Code configuration
  // ============================================================
  // Location: .claude/settings.json (project) or ~/.claude/settings.json (global)
  // Hooks defined here run automatically during Claude sessions
  // ============================================================

  // ------------------------------------------------------------
  // PreToolUse HOOKS
  // ------------------------------------------------------------
  // Run BEFORE a tool executes. Can approve/deny the action.
  // Use cases: security validation, path restrictions, logging
  // ------------------------------------------------------------
  "PreToolUse": [
    {
      // "matcher" determines which tools trigger this hook
      // Options: "*" (all), "Write", "Read", "Bash", "Edit", "Write|Edit" (regex)
      "matcher": "Write|Edit",

      "hooks": [
        {
          // Hook types: "command" (run script) or "prompt" (LLM validates)
          "type": "command",

          // Script to run. Use ${CLAUDE_PROJECT_DIR} for project root
          // The script receives JSON via stdin with tool context
          "command": "bash ${CLAUDE_PROJECT_DIR}/.claude/skills/demo-skill/scripts/validate.sh",

          // Optional: timeout in seconds (default varies by type)
          "timeout": 30
        }
      ]
    }
  ]

  // ------------------------------------------------------------
  // OTHER HOOK EVENTS YOU CAN USE
  // ------------------------------------------------------------

  // "PostToolUse"     - runs AFTER tool completes
  // "SessionStart"    - runs when Claude session begins
  // "Stop"            - runs before Claude stops responding
  // "UserPromptSubmit"- runs when user sends a message
}
```

## Hook Types

| Type | Description | Use Case |
|------|-------------|----------|
| `command` | Runs a shell script | Validation, logging, external integrations |
| `prompt` | LLM evaluates a prompt | Context-aware decisions, complex logic |

## Exit Codes (for command hooks)

| Exit Code | Meaning |
|-----------|---------|
| 0 | Approve - tool proceeds |
| 2 | Deny - tool blocked, JSON to stderr explains why |
| Other | Error - tool blocked |

## Environment Variables Available to Hooks

| Variable | Description |
|----------|-------------|
| `CLAUDE_PROJECT_DIR` | Project root directory |
| `CLAUDE_ENV_FILE` | File to persist env vars (SessionStart only) |

## JSON Input to Hooks (via stdin)

```json
{
  "session_id": "abc123",
  "tool_name": "Write",
  "tool_input": { "file_path": "/path/to/file", "content": "..." },
  "cwd": "/current/dir",
  "hook_event_name": "PreToolUse"
}
```
