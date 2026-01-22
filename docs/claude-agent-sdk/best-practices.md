# Best Practices

Patterns and antipatterns for building reliable agents.

## Planning & Workflow

### Explore-Plan-Code-Commit

Don't jump straight to coding:

```
1. Explore - Search codebase, understand structure
2. Plan - Think through approach, identify risks
3. Code - Implement with understanding
4. Commit - Verify before finalizing
```

### Ask Claude to Plan First

```typescript
const prompt = `Before implementing, first:
1. Search the codebase for existing patterns
2. List files that will need changes
3. Outline your approach
4. Then implement`;
```

### Test-Driven Development

Write tests first, let agent iterate:

```typescript
const prompt = `1. Write failing tests for the feature
2. Confirm they fail
3. Implement until tests pass
4. Refactor if needed`;
```

## Context Management

### Clear Between Tasks

Context accumulation hurts performance:

```typescript
// In interactive sessions
// User: /clear

// Programmatically - start fresh session
const newSession = query('New task', { ...options, sessionId: undefined });
```

### Use Subagents for Large Data

When most gathered info proves irrelevant:

```typescript
// Instead of loading everything into main context
{
  task: 'Analyze all 500 test files for flaky tests',
  tools: ['Read', 'Glob', 'Grep']
}
// Subagent processes, returns only relevant findings
```

### Agentic Search Over Semantic Search

Let agents use grep/glob selectively:

```diff
- // Load all files into context
- const files = await loadAllFiles('/src');

+ // Let agent search selectively
+ tools: ['Glob', 'Grep', 'Read']
+ // Agent finds what it needs
```

## Tool Design

### Provide Usage Examples

JSON schema alone isn't enough:

```typescript
{
  name: 'query_database',
  description: `Query the database.

Examples:
- Find user: {"table": "users", "where": {"email": "x@y.com"}}
- List recent: {"table": "orders", "orderBy": "created_at", "limit": 10}
- Join: {"sql": "SELECT * FROM users JOIN orders ON..."}

Note: Use 'sql' for complex queries, structured params for simple ones.`
}
```

### Return Actionable Errors

```typescript
handler: async (input) => {
  try {
    return { content: [{ type: 'text', text: result }] };
  } catch (e) {
    // Bad: return { content: [{ type: 'text', text: 'Error' }] };
    // Good:
    return {
      content: [{
        type: 'text',
        text: `Failed: ${e.message}

To fix:
1. Check that ${input.path} exists
2. Ensure you have read permissions
3. Try with absolute path`
      }]
    };
  }
}
```

### Build Self-Checking Agents

Agents that verify output are more reliable:

```typescript
const prompt = `After making changes:
1. Run the linter
2. Run affected tests
3. If failures, fix them
4. Only report done when verified`;
```

## Reliability

### Set Turn Limits

Prevent runaway loops:

```typescript
const options = {
  maxTurns: 50,  // Safety rail
  // ...
};
```

### Provide Rules-Based Feedback

Clear validation rules:

```typescript
{
  event: 'PostToolUse',
  matcher: 'Write',
  handler: async (ctx) => {
    const issues = [];

    if (ctx.input.path.endsWith('.ts')) {
      // Check TypeScript validity
      const { errors } = await typecheck(ctx.input.path);
      if (errors.length) {
        issues.push(`TypeScript errors:\n${errors.join('\n')}`);
      }
    }

    if (issues.length) {
      return {
        hookSpecificOutput: {
          feedback: issues.join('\n\n')
        }
      };
    }
    return {};
  }
}
```

### Visual Feedback for UI

Screenshot and iterate:

```typescript
const prompt = `After implementing UI changes:
1. Take a screenshot
2. Verify it matches requirements
3. If not, adjust and repeat`;
```

## Antipatterns

### ❌ Jumping Straight to Code

```diff
- "Implement user authentication"
+ "First explore existing auth patterns in the codebase, then plan the implementation, then code"
```

### ❌ Vague Instructions

```diff
- "Make it better"
+ "Reduce response time by implementing caching for the /api/users endpoint"
```

### ❌ Too Many Instructions at Once

```diff
- Massive CLAUDE.md with 100 rules

+ Start small, iterate based on actual issues
+ Test instructions like any prompt
```

### ❌ Not Course-Correcting

```diff
- Let agent run for 50 turns on wrong path

+ Interrupt early when approach seems off
+ "Stop. Let's reconsider the approach..."
```

### ❌ Letting Context Accumulate

```diff
- Work on 10 unrelated tasks in one session

+ /clear between distinct tasks
+ Start fresh sessions for new work
```

## Prompt Engineering

### Be Specific

```diff
- "Add error handling"
+ "Add try-catch around the API call in fetchUsers(). On error, log to console and return empty array."
```

### Provide Context

```diff
- "Fix the bug"
+ "Fix the bug where users see stale data after updating their profile. The issue is likely in the cache invalidation in UserService.update()"
```

### Define Success

```diff
- "Improve performance"
+ "Reduce page load time to under 2 seconds. Currently it's 5s due to unoptimized images."
```

## Debugging

### Agent Stuck in Loop

1. Check `maxTurns` is set
2. Look for contradictory instructions
3. Simplify the task
4. Clear context and restart

### Unexpected Tool Usage

1. Review tool descriptions
2. Add negative examples ("Do NOT use X for Y")
3. Restrict tool set if possible

### Poor Output Quality

1. Add examples of expected output
2. Break into smaller tasks
3. Add verification step
4. Try explicit planning phase
