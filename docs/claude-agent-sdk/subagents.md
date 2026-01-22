# Subagents

Separate agent instances for focused subtasks with isolated context.

## Why Subagents?

| Benefit | Description |
|---------|-------------|
| Context isolation | Separate context prevents overload |
| Parallelization | Multiple subagents run concurrently |
| Specialized instructions | Tailored prompts per subagent |
| Tool restrictions | Different tool access per subagent |

## Creating Subagents

### 1. Programmatic (Recommended for SDK)

```typescript
import { query } from '@anthropic-ai/claude-agent-sdk';

for await (const message of query({
  prompt: "Review the auth module for security issues",
  options: {
    allowedTools: ['Read', 'Grep', 'Glob', 'Task'],  // Task REQUIRED
    agents: {
      'code-reviewer': {
        description: 'Expert code reviewer. Use for quality/security reviews.',
        prompt: `You are a code review specialist...`,
        tools: ['Read', 'Grep', 'Glob'],
        model: 'sonnet'
      }
    }
  }
})) {
  if ('result' in message) console.log(message.result);
}
```

### 2. Filesystem-based

`.claude/agents/code-reviewer.md`:

```yaml
---
name: code-reviewer
description: Expert code reviewer
tools: Read, Grep, Glob
---

You are a code review specialist...
```

### 3. Built-in Agents

Available when `Task` in `allowedTools`:

| Agent | Model | Tools | Purpose |
|-------|-------|-------|---------|
| Explore | Haiku | Read-only | Fast codebase search |
| Plan | Inherits | Read-only | Research for planning |
| general-purpose | Inherits | All | Complex multi-step tasks |

## AgentDefinition Options

| Field | Type | Required | Description |
|-------|------|----------|-------------|
| `description` | string | **Yes** | When to use this agent (Claude uses for delegation) |
| `prompt` | string | **Yes** | System prompt defining role/behavior |
| `tools` | string[] | No | Allowed tools (inherits from parent if omitted) |
| `model` | 'sonnet' \| 'opus' \| 'haiku' \| 'inherit' | No | Model override |

**Critical**: Subagents cannot spawn subagents. Never include `Task` in subagent's tools.

## Context Isolation

- Separate context from main agent
- Cannot see main conversation or other subagents
- Starts fresh with only task description
- Only final result returns to parent

```
Main Agent Context
├── User conversation
├── Previous tool results
└── Spawns subagents ──┬── Subagent 1 (isolated)
                       ├── Subagent 2 (isolated)
                       └── Subagent 3 (isolated)
```

## Parallel vs Sequential

### Foreground (Sequential)

Default - blocks until complete:
- Permission prompts pass through to user
- Interactive clarifying questions
- Full tool access including MCP

### Background (Parallel)

Run multiple simultaneously:
- Main conversation continues
- Auto-deny permissions not pre-approved
- **MCP tools NOT available**

Trigger: Ask Claude "run in background" or press **Ctrl+B**.

## Use Cases

### 1. Large Codebase Analysis

```
Use a subagent to run tests and report only failures
```

Verbose output stays in subagent context; only summary returns.

### 2. Specialized Expertise

```typescript
'security-scanner': {
  description: 'Security expert for vulnerability assessment',
  prompt: `You are a security specialist focused on OWASP Top 10...`,
  tools: ['Read', 'Grep', 'Glob'],
  model: 'opus'  // More capable for security
}
```

### 3. Tool Restriction (Safety)

```typescript
'code-analyzer': {
  description: 'Static analysis without modifications',
  prompt: `Analyze code WITHOUT making changes.`,
  tools: ['Read', 'Grep', 'Glob']  // No Edit, Write, Bash
}
```

### 4. Cost Optimization

```typescript
'quick-search': {
  description: 'Fast file search',
  prompt: 'Find files and provide quick summaries.',
  tools: ['Read', 'Grep', 'Glob'],
  model: 'haiku'  // Fast, low-cost
}
```

## Common Tool Combinations

| Use Case | Tools |
|----------|-------|
| Read-only analysis | `Read`, `Grep`, `Glob` |
| Test execution | `Bash`, `Read`, `Grep` |
| Code modification | `Read`, `Edit`, `Write`, `Grep`, `Glob` |
| Full access | Omit `tools` (inherits all) |

## Monitoring with Hooks

```typescript
const options = {
  hooks: {
    SubagentStart: [{
      hooks: [async (input) => {
        console.log(`Started: ${input.agent_type}`);
        return {};
      }]
    }],
    SubagentStop: [{
      hooks: [async (input, toolUseId) => {
        console.log(`Completed: ${toolUseId}`);
        return {};
      }]
    }]
  }
};
```

### Hooks in Filesystem Agents

```yaml
---
name: db-reader
description: Execute read-only database queries
tools: Bash
hooks:
  PreToolUse:
    - matcher: "Bash"
      hooks:
        - type: command
          command: "./scripts/validate-readonly-query.sh"
---
```

## Resuming Subagents

Continue where subagent left off:

```typescript
// First invocation - capture agentId
let agentId, sessionId;

for await (const msg of query({ prompt: "Use Explore agent...", options })) {
  if ('session_id' in msg) sessionId = msg.session_id;
  // agentId appears in Task tool results
}

// Resume with full context
for await (const msg of query({
  prompt: `Resume agent ${agentId} and continue...`,
  options: { resume: sessionId }  // REQUIRED
})) { ... }
```

## Cost Considerations

- Each subagent has separate token consumption
- Results include `usage` object and `total_cost_usd`

| Model | Cost | Speed | Use Case |
|-------|------|-------|----------|
| `haiku` | Lowest | Fastest | Simple searches |
| `sonnet` | Medium | Balanced | Most tasks |
| `opus` | Highest | Slowest | Complex analysis |

## Best Practices

### DO

1. Write clear descriptions for automatic delegation
2. Limit tool access to what's necessary
3. Use focused prompts (one task per subagent)
4. Route simple tasks to faster models
5. Track costs in production

### DON'T

1. Include `Task` in subagent tools (can't spawn sub-subagents)
2. Use vague descriptions ("Helper agent")
3. Grant unnecessary tools
4. Forget `Task` in parent's `allowedTools`
5. Use `bypassPermissions` carelessly

## Troubleshooting

### Claude Not Delegating

1. Check `Task` in `allowedTools`
2. Use explicit prompting: "Use the code-reviewer agent to..."
3. Improve description clarity

### Permission Prompts Multiplying

- Subagents don't inherit parent permissions
- Use `PreToolUse` hooks to auto-approve
- Configure permission rules for subagent sessions

### Background Tool Failures

- Auto-deny for unapproved permissions
- MCP tools unavailable in background
- Resume in foreground to retry interactively
