---
name: orchestrate
description: >-
  Build complete apps by coordinating multiple specialized agents.
  Use when user wants full-stack apps, end-to-end builds, or multi-agent coordination.
version: 0.2.0
allowed-tools: Task, AskUserQuestion
allowed-subagents:
  - deep-researcher
  - nextjs-architect
  - shadcn-architect
  - shadcn-implementer
  - vercel-ops
triggers:
  - "build me"
  - "full-stack"
  - "end-to-end"
  - "complete app"
  - "orchestrate"
display_on_activation: |
  🎭 Orchestrator activated - coordinating specialized agents
---

# /orchestrate - Multi-Agent App Builder

Coordinates specialized agents to build complete applications.

## Usage

```
/orchestrate <description of what you want to build>
```

## Examples

- `/orchestrate build me a todo app with AI-powered suggestions`
- `/orchestrate create a dashboard with charts and dark mode`
- `/orchestrate full-stack blog with auth and comments`

## Instructions

YOU (main Claude) orchestrate directly. Execute phases sequentially:

### Phase 0: Research

Launch `deep-researcher` first:
```
Task tool:
  subagent_type: deep-researcher
  prompt: "Research {tech stack from request}.

           CRITICAL REQUIREMENTS:
           1. Make at least 2 MCP Context7 calls (resolve-library-id + query-docs)
           2. Query for LATEST versions (Next.js 16+, AI SDK v4+)
           3. MUST write findings to .claude/doc/{project}/research.md BEFORE responding

           Focus on: latest APIs, best practices, common patterns."
```

Wait for completion before Phase 1.

### Phase 1: Architecture (Sequential)

**1a. Next.js Architecture**
```
Task tool:
  subagent_type: nextjs-architect
  prompt: "Design Next.js app for: {request}

           CRITICAL REQUIREMENTS:
           1. Make at least 2 MCP calls to get latest Next.js docs
           2. Use LATEST Next.js version (16+) - verify via MCP
           3. MUST write plan to .claude/doc/{project}/nextjs-plan.md BEFORE responding

           Reference: .claude/doc/{project}/research.md"
```

**1b. ShadCN UI Architecture**
```
Task tool:
  subagent_type: shadcn-architect
  prompt: "Design UI for: {request}

           CRITICAL REQUIREMENTS:
           1. Make at least 2 MCP calls for ShadCN component docs
           2. MUST write plan to .claude/doc/{project}/shadcn-plan.md BEFORE responding

           Reference: .claude/doc/{project}/research.md
           Reference: .claude/doc/{project}/nextjs-plan.md"
```

### Phase 1c: Verify Outputs

After each agent completes, verify output files exist:
```
Use Glob tool to check:
- .claude/doc/{project}/research.md (after Phase 0)
- .claude/doc/{project}/nextjs-plan.md (after 1a)
- .claude/doc/{project}/shadcn-plan.md (after 1b)

If file missing: RE-RUN the agent with explicit reminder to write file first.
```

### Phase 2: Merge + Confirm

1. Read all plans (verify they exist first!)
2. Create `.claude/doc/{project}/combined-plan.md`
3. Use `AskUserQuestion` to confirm before implementation

### Phase 3: Implementation

After approval:
```
Task tool:
  subagent_type: shadcn-implementer
  prompt: "Implement per .claude/doc/{project}/combined-plan.md"
```

### Phase 4: Deploy (optional)

If requested:
```
Task tool:
  subagent_type: vercel-ops
  prompt: "Deploy app to Vercel"
```

## Pipeline

```
Phase 0: Research
└── deep-researcher
         │
         ▼
Phase 1: Architecture
├── nextjs-architect
└── shadcn-architect
         │
         ▼
Phase 2: Merge + Confirm
         │ (user approves)
         ▼
Phase 3: Implementation
└── shadcn-implementer
         │
         ▼
Phase 4: Deploy (optional)
└── vercel-ops
```

## Output Location

`.claude/doc/{project-name}/`
- `research.md`
- `nextjs-plan.md`
- `shadcn-plan.md`
- `combined-plan.md`
