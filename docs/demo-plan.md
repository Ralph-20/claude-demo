# Claude Code Demo Plan

Live demo showing skills, agents, and MCP context isolation.

## Setup

**MCPs available**: context7, glean, linear, nextjs, vercel, (github - WIP)

## Demo Flow

### Part 1: Simple Skills

Show basic slash commands that wrap common workflows:
- `/linear` - fetch and summarize ticket
- `/dr` - deep research with context7

### Part 2: Subagents

Show Task tool spawning specialized agents:
- `Explore` agent for codebase questions
- Custom agent for focused work

### Part 3: Context Isolation (Key Demo)

**The reveal**: disable MCPs in main window, show subagents still have access in their own context.

1. Disable context7/glean in settings
2. Ask main Claude something that needs docs - it can't
3. Spawn subagent with MCP access - it can
4. Show the isolation: main context stays clean, subagent does the heavy lifting

**Why this matters**: keeps main context focused, delegates specialized tools to specialized agents.

## TODO

- [ ] Get github MCP working
- [ ] Create minimal example skill
- [ ] Test context isolation flow
