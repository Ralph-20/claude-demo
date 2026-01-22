# Claude Agent SDK Reference

Best practices and patterns for building agents with Claude Agent SDK.

## Quick Reference

| Doc | Contents |
|-----|----------|
| [Overview](./overview.md) | Architecture, core concepts, entry points |
| [Tools](./tools.md) | Built-in tools, custom tools, MCP |
| [Permissions](./permissions.md) | Permission modes, approval flows |
| [Hooks](./hooks.md) | Lifecycle hooks, validation, logging |
| [Subagents](./subagents.md) | Parallel execution, context isolation |
| [Agent Skills](./agent-skills.md) | Modular capabilities, SKILL.md, invocation |
| [Best Practices](./best-practices.md) | Patterns, antipatterns, debugging |
| [Security](./security.md) | Isolation, hardening, credential management |

## Key Concepts for Implementation Planning

### 1. Agent Loop

```
Gather Context → Take Action → Verify → Repeat
```

### 2. Tool Selection

| Goal | Tools |
|------|-------|
| Read-only analysis | `Read`, `Glob`, `Grep` |
| Code modification | + `Edit`, `Write` |
| Full automation | + `Bash` |
| Web access | + `WebSearch`, `WebFetch` |
| Complex tasks | + `Task` (subagents) |

### 3. Permission Modes

| Mode | When to Use |
|------|------------|
| `default` | Interactive apps with approval UI |
| `acceptEdits` | Trusted dev environments |
| `dontAsk` | CI/CD, automated pipelines |
| `bypassPermissions` | Fully sandboxed containers |

### 4. Critical Patterns

- **Explore before coding** - Let agent search codebase first
- **Set `maxTurns`** - Always have a safety limit
- **Use subagents** - Isolate context for large tasks
- **Clear between tasks** - Don't let context accumulate
- **Verify output** - Build self-checking agents

### 5. Security Non-Negotiables

- Container isolation (non-root, dropped caps)
- No credential exposure (use proxy injection)
- Path validation (prevent traversal)
- Dangerous command blocking
- Audit logging

## Planning an Implementation

When planning a project using Claude Agent SDK:

1. **Define scope** - What should the agent do?
2. **Choose tools** - Minimum set needed
3. **Set permissions** - How much autonomy?
4. **Design hooks** - What needs validation/logging?
5. **Plan isolation** - Container/sandbox strategy
6. **Handle credentials** - Proxy pattern if needed
7. **Set limits** - maxTurns, resources

See individual docs for details on each area.
