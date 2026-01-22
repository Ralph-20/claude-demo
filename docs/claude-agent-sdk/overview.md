# Claude Agent SDK Overview

Build AI agents that autonomously read files, run commands, search the web, edit code, and more. Same tools, agent loop, and context management that power Claude Code.

## Architecture

```
┌─────────────────────────────────────────┐
│              Your Application           │
├─────────────────────────────────────────┤
│           Claude Agent SDK              │
│  ┌─────────┐ ┌─────────┐ ┌───────────┐  │
│  │ query() │ │  Tools  │ │  Hooks    │  │
│  └────┬────┘ └────┬────┘ └─────┬─────┘  │
│       │           │            │        │
│       ▼           ▼            ▼        │
│  ┌─────────────────────────────────────┐│
│  │          Agent Loop                 ││
│  │  1. Gather Context                  ││
│  │  2. Take Action (via tools)         ││
│  │  3. Verify Work                     ││
│  │  4. Repeat until done               ││
│  └─────────────────────────────────────┘│
└─────────────────────────────────────────┘
```

## Core Entry Point

```typescript
import { query, ClaudeAgentOptions } from '@anthropic-ai/claude-agent-sdk';

const options: ClaudeAgentOptions = {
  tools: ['Read', 'Write', 'Edit', 'Bash', 'Glob', 'Grep'],
  permissionMode: 'default',
  maxTurns: 50,
  hooks: [],
  mcpServers: []
};

for await (const message of query('Build a REST API', options)) {
  // Handle streaming messages
}
```

## Key Components

| Component | Purpose |
|-----------|---------|
| `query()` | Main entry point, returns async iterator |
| Tools | Actions the agent can take |
| Hooks | Intercept execution at key points |
| Sessions | Persist state across interactions |
| Subagents | Parallel task execution |

## Built-in Tools

| Tool | Purpose |
|------|---------|
| `Read` | Read file contents |
| `Write` | Create/overwrite files |
| `Edit` | Modify existing files |
| `Bash` | Execute shell commands |
| `Glob` | Find files by pattern |
| `Grep` | Search file contents |
| `WebSearch` | Search the web |
| `WebFetch` | Fetch URL content |
| `AskUserQuestion` | Prompt user for input |
| `Task` | Spawn subagents |

## Tool Set Patterns

| Tools | Capability |
|-------|------------|
| `Read`, `Glob`, `Grep` | Read-only analysis |
| `Read`, `Edit`, `Glob` | Analyze and modify code |
| `Read`, `Edit`, `Bash`, `Glob`, `Grep` | Full automation |

## Sessions

Sessions maintain context across exchanges:

```typescript
// Capture session_id from init message
let sessionId: string;

for await (const msg of query('Start task', options)) {
  if (msg.type === 'init') {
    sessionId = msg.session_id;
  }
}

// Resume later
for await (const msg of query('Continue', { ...options, sessionId })) {
  // Continues with full context
}
```

## Message Types

The agent loop yields various message types:

- `init` - Session started, contains `session_id`
- `assistant` - Claude's response with tool calls
- `result` - Tool execution results
- `system` - System messages/errors

## Context Management

- **Automatic compaction** - Summarizes as context limits approach
- **Subagent isolation** - Separate context per subagent
- **Agentic search** - Let agents use grep/glob to selectively load content

## Links

- [Quickstart](./quickstart.md)
- [Tools](./tools.md)
- [Permissions](./permissions.md)
- [Hooks](./hooks.md)
- [Subagents](./subagents.md)
- [Best Practices](./best-practices.md)
- [Security](./security.md)
