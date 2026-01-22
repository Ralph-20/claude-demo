# Permissions

Control what tools the agent can use and when approval is required.

## Permission Modes

| Mode | Behavior | Use Case |
|------|----------|----------|
| `default` | Unmatched tools trigger `canUseTool` callback | Custom approval flows |
| `acceptEdits` | Auto-approve file edits and filesystem ops | Trusted dev workflows |
| `dontAsk` | Auto-deny unless explicitly allowed | CI/CD, batch processing |
| `bypassPermissions` | All tools run without prompts | Controlled/sandboxed envs |

## Setting Permission Mode

```typescript
const options: ClaudeAgentOptions = {
  permissionMode: 'default',
  // or 'acceptEdits', 'dontAsk', 'bypassPermissions'
};
```

## Custom Approval Flow

With `default` mode, implement `canUseTool`:

```typescript
const options = {
  permissionMode: 'default',
  canUseTool: async (toolName, input) => {
    // Dangerous commands need approval
    if (toolName === 'Bash' && input.command.includes('rm -rf')) {
      const approved = await promptUser(`Allow: ${input.command}?`);
      return approved ? 'allow' : 'deny';
    }

    // Auto-approve reads
    if (['Read', 'Glob', 'Grep'].includes(toolName)) {
      return 'allow';
    }

    // Ask for everything else
    return 'ask';
  }
};
```

## Return Values

| Return | Effect |
|--------|--------|
| `'allow'` | Tool executes immediately |
| `'deny'` | Tool blocked, agent notified |
| `'ask'` | Prompt user (or use default behavior) |

## Per-Tool Permissions

Fine-grained control:

```typescript
const options = {
  permissionMode: 'default',
  toolPermissions: {
    'Read': 'allow',
    'Glob': 'allow',
    'Grep': 'allow',
    'Write': 'ask',
    'Edit': 'ask',
    'Bash': 'deny'  // Never allow shell
  }
};
```

## Environment-Based Permissions

```typescript
const options = {
  permissionMode: process.env.NODE_ENV === 'production'
    ? 'dontAsk'
    : 'default'
};
```

## Best Practices

### 1. Least Privilege

Only enable tools the agent actually needs:

```typescript
// Read-only analysis
const options = {
  tools: ['Read', 'Glob', 'Grep'],
  permissionMode: 'acceptEdits'  // Still safe, no write tools
};
```

### 2. Sandbox Dangerous Operations

If you need Bash, sandbox it:

```typescript
canUseTool: async (tool, input) => {
  if (tool === 'Bash') {
    // Only allow in specific directory
    if (!input.cwd?.startsWith('/workspace/')) {
      return 'deny';
    }
    // Block dangerous patterns
    const blocked = ['rm -rf', 'sudo', '> /dev'];
    if (blocked.some(p => input.command.includes(p))) {
      return 'deny';
    }
  }
  return 'allow';
}
```

### 3. Log All Actions

For audit trails:

```typescript
canUseTool: async (tool, input) => {
  await logToAudit({ tool, input, timestamp: Date.now() });
  return 'allow';
}
```

## Subagent Permissions

Subagents can have restricted permissions:

```typescript
// Main agent
const options = {
  tools: ['Read', 'Write', 'Edit', 'Bash', 'Task'],
  permissionMode: 'default'
};

// Subagent (spawned via Task) gets restricted tools
// Configure in subagent definition
```

See [Subagents](./subagents.md) for details.
