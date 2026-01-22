# Hooks

Intercept agent execution at key points for logging, validation, modification, or security enforcement.

## Available Hooks

| Hook | When | Use Case |
|------|------|----------|
| `PreToolUse` | Before tool executes | Block, modify, or allow |
| `PostToolUse` | After tool executes | Log, audit, respond |
| `Stop` | Agent stops | Cleanup, final logging |
| `SessionStart` | Session begins | Initialization |
| `SessionEnd` | Session ends | Cleanup |
| `SubagentStart` | Subagent spawns | Track parallel tasks |
| `SubagentStop` | Subagent finishes | Aggregate results |

## Hook Structure

```typescript
interface Hook {
  event: 'PreToolUse' | 'PostToolUse' | 'Stop' | ...;
  matcher?: string;  // Tool name filter (PreToolUse/PostToolUse only)
  handler: (context: HookContext) => Promise<HookResult>;
}
```

## PreToolUse Hook

Block, modify, or allow tool calls:

```typescript
const securityHook: Hook = {
  event: 'PreToolUse',
  matcher: 'Bash',  // Only fires for Bash tool
  handler: async (ctx) => {
    const { command } = ctx.input;

    // Block dangerous commands
    if (command.includes('rm -rf /')) {
      return {
        hookSpecificOutput: {
          permissionDecision: 'deny',
          message: 'Dangerous command blocked'
        }
      };
    }

    // Allow safe commands
    return {
      hookSpecificOutput: {
        permissionDecision: 'allow'
      }
    };
  }
};
```

### Modifying Input

```typescript
handler: async (ctx) => {
  // Add safety flag to all git commands
  if (ctx.input.command.startsWith('git')) {
    return {
      hookSpecificOutput: {
        permissionDecision: 'allow',
        updatedInput: {
          ...ctx.input,
          command: ctx.input.command + ' --dry-run'
        }
      }
    };
  }
  return { hookSpecificOutput: { permissionDecision: 'allow' } };
}
```

## PostToolUse Hook

React to tool results:

```typescript
const loggingHook: Hook = {
  event: 'PostToolUse',
  handler: async (ctx) => {
    await logToDatabase({
      tool: ctx.toolName,
      input: ctx.input,
      output: ctx.output,
      duration: ctx.duration,
      timestamp: Date.now()
    });

    // No return needed unless injecting feedback
    return {};
  }
};
```

### Injecting Feedback

```typescript
handler: async (ctx) => {
  if (ctx.toolName === 'Write' && ctx.output.includes('syntax error')) {
    return {
      hookSpecificOutput: {
        feedback: 'File has syntax errors. Please fix before continuing.'
      }
    };
  }
  return {};
}
```

## Lifecycle Hooks

```typescript
const lifecycleHooks: Hook[] = [
  {
    event: 'SessionStart',
    handler: async (ctx) => {
      console.log(`Session ${ctx.sessionId} started`);
      return {};
    }
  },
  {
    event: 'SessionEnd',
    handler: async (ctx) => {
      await cleanup(ctx.sessionId);
      return {};
    }
  },
  {
    event: 'Stop',
    handler: async (ctx) => {
      console.log(`Agent stopped: ${ctx.reason}`);
      return {};
    }
  }
];
```

## Subagent Hooks

Track parallel task execution:

```typescript
const subagentHooks: Hook[] = [
  {
    event: 'SubagentStart',
    handler: async (ctx) => {
      console.log(`Subagent ${ctx.subagentId} started: ${ctx.task}`);
      return {};
    }
  },
  {
    event: 'SubagentStop',
    handler: async (ctx) => {
      console.log(`Subagent ${ctx.subagentId} finished`);
      await aggregateResults(ctx.subagentId, ctx.output);
      return {};
    }
  }
];
```

## Registering Hooks

```typescript
const options: ClaudeAgentOptions = {
  hooks: [
    securityHook,
    loggingHook,
    ...lifecycleHooks,
    ...subagentHooks
  ]
};
```

## Common Patterns

### Security Enforcement

```typescript
{
  event: 'PreToolUse',
  matcher: 'Bash',
  handler: async (ctx) => {
    const blocklist = ['rm -rf', 'sudo', 'chmod 777', '> /etc'];
    const blocked = blocklist.find(p => ctx.input.command.includes(p));

    if (blocked) {
      return {
        hookSpecificOutput: {
          permissionDecision: 'deny',
          message: `Blocked pattern: ${blocked}`
        }
      };
    }
    return { hookSpecificOutput: { permissionDecision: 'allow' } };
  }
}
```

### Cost Tracking

```typescript
{
  event: 'PostToolUse',
  handler: async (ctx) => {
    if (ctx.usage) {
      await trackCost({
        inputTokens: ctx.usage.input_tokens,
        outputTokens: ctx.usage.output_tokens,
        model: ctx.model
      });
    }
    return {};
  }
}
```

### File Write Validation

```typescript
{
  event: 'PreToolUse',
  matcher: 'Write',
  handler: async (ctx) => {
    const { path, content } = ctx.input;

    // Prevent writing outside workspace
    if (!path.startsWith('/workspace/')) {
      return {
        hookSpecificOutput: {
          permissionDecision: 'deny',
          message: 'Can only write to /workspace/'
        }
      };
    }

    // Prevent secrets in files
    if (content.match(/api[_-]?key|password|secret/i)) {
      return {
        hookSpecificOutput: {
          permissionDecision: 'deny',
          message: 'Content appears to contain secrets'
        }
      };
    }

    return { hookSpecificOutput: { permissionDecision: 'allow' } };
  }
}
```

## Debugging Hooks

Common issues:

1. **Hook not firing**
   - Event name is case-sensitive (`PreToolUse` not `preToolUse`)
   - Matcher must match tool name exactly
   - Matchers only filter by tool name, not file paths

2. **Modified input not applied**
   - Must return `permissionDecision: 'allow'` with `updatedInput`

3. **Hook errors crashing agent**
   - Wrap handler in try/catch
   - Return safe default on error
