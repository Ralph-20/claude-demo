# Tools

Tools are the primary building blocks for agent execution. They're prominent in Claude's context window, making them the primary actions Claude considers.

## Built-in Tools

### File Operations

| Tool | Description | Use Case |
|------|-------------|----------|
| `Read` | Read file contents | Analyzing code, configs |
| `Write` | Create/overwrite files | New files, full rewrites |
| `Edit` | Modify specific parts | Targeted changes |
| `Glob` | Find files by pattern | Locate files by name/ext |
| `Grep` | Search file contents | Find code patterns |

### System Operations

| Tool | Description | Use Case |
|------|-------------|----------|
| `Bash` | Execute shell commands | Build, test, git |

### Web Operations

| Tool | Description | Use Case |
|------|-------------|----------|
| `WebSearch` | Search the web | Find docs, solutions |
| `WebFetch` | Fetch URL content | Read web pages |

### Agent Operations

| Tool | Description | Use Case |
|------|-------------|----------|
| `Task` | Spawn subagents | Parallel/isolated work |
| `AskUserQuestion` | Prompt for input | Clarifications |

## Enabling Tools

```typescript
const options: ClaudeAgentOptions = {
  tools: ['Read', 'Write', 'Edit', 'Bash', 'Glob', 'Grep']
};
```

## Custom Tools

Define custom tools with JSON schema:

```typescript
const customTool = {
  name: 'get_weather',
  description: 'Get current weather for a location',
  input_schema: {
    type: 'object',
    properties: {
      location: {
        type: 'string',
        description: 'City name'
      }
    },
    required: ['location']
  },
  handler: async (input) => {
    const weather = await fetchWeather(input.location);
    return {
      content: [{
        type: 'text',
        text: JSON.stringify(weather)
      }]
    };
  }
};

const options = {
  customTools: [customTool]
};
```

## Tool Design Best Practices

### 1. Provide Clear Descriptions

JSON schemas define structure but can't express usage patterns. Add examples:

```typescript
{
  name: 'search_database',
  description: `Search the database for records.

Example usage:
- Simple search: {"query": "user emails"}
- With filters: {"query": "orders", "status": "pending"}
- Date range: {"query": "logs", "after": "2024-01-01"}`,
  input_schema: { ... }
}
```

### 2. Return Meaningful Errors

Never throw exceptions. Return error info as content:

```typescript
handler: async (input) => {
  try {
    const result = await doThing(input);
    return { content: [{ type: 'text', text: JSON.stringify(result) }] };
  } catch (e) {
    return {
      content: [{
        type: 'text',
        text: `Error: ${e.message}. Try: ${suggestFix(e)}`
      }]
    };
  }
}
```

### 3. Keep Tools Focused

Each tool should do one thing well. Split complex operations:

```diff
- // Bad: One mega-tool
- name: 'manage_database'  // create, read, update, delete all in one

+ // Good: Focused tools
+ name: 'db_query'     // Read
+ name: 'db_insert'    // Create
+ name: 'db_update'    // Update
+ name: 'db_delete'    // Delete
```

### 4. Validate Inputs

Validate before executing:

```typescript
handler: async (input) => {
  if (!input.path.startsWith('/allowed/')) {
    return {
      content: [{
        type: 'text',
        text: 'Error: Path must be under /allowed/'
      }]
    };
  }
  // proceed
}
```

## MCP Tools

Connect to MCP (Model Context Protocol) servers for additional tools:

```typescript
const options = {
  mcpServers: [
    {
      name: 'github',
      command: 'npx',
      args: ['-y', '@modelcontextprotocol/server-github']
    }
  ]
};
```

MCP tools automatically become available to the agent.

## Tool Selection by Use Case

| Use Case | Recommended Tools |
|----------|------------------|
| Code analysis | `Read`, `Glob`, `Grep` |
| Code modification | `Read`, `Edit`, `Glob` |
| Full automation | All file + `Bash` |
| Web research | `WebSearch`, `WebFetch` |
| Interactive | + `AskUserQuestion` |
| Complex tasks | + `Task` (subagents) |
