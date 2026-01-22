# Agent Skills

Modular, filesystem-based capabilities that extend Claude's functionality.

## Core Concept

Skills package instructions + metadata + optional resources. Claude:
1. Discovers skills at startup (loads only metadata)
2. Activates when request matches description
3. Loads full instructions only when triggered

```
my-skill/
├── SKILL.md              # Required
├── reference.md          # Optional - loaded when needed
└── scripts/
    └── helper.py         # Optional - executed, not loaded
```

## SKILL.md Format

```yaml
---
name: your-skill-name
description: Brief description - determines when Claude uses this skill
---

# Your Skill Name

## Instructions
Clear, step-by-step guidance for Claude
```

## Progressive Disclosure

| Level | When Loaded | Token Cost |
|-------|-------------|------------|
| 1: Metadata | Always (startup) | ~100 tokens/skill |
| 2: Instructions | When triggered | Under 5k tokens |
| 3+: Resources | As needed | Unlimited |

## Skill Locations (Priority Order)

| Location | Path | Scope |
|----------|------|-------|
| Enterprise | Managed settings | All org users |
| Personal | `~/.claude/skills/` | You, all projects |
| Project | `.claude/skills/` | Anyone in repo |
| Plugin | Bundled with plugins | Plugin users |

## Configuration Options

### Required Fields

```yaml
---
name: skill-name          # lowercase, hyphens, max 64 chars
description: ...          # max 1024 chars, what + when to use
---
```

### Optional Fields

| Field | Description | Default |
|-------|-------------|---------|
| `allowed-tools` | Auto-approved tools | Inherits |
| `model` | Model override | Conversation's model |
| `context` | `fork` for isolated subagent | Inline |
| `agent` | Agent type when forked | `general-purpose` |
| `hooks` | Lifecycle hooks | None |
| `user-invocable` | Show in slash menu | `true` |
| `disable-model-invocation` | Block Skill tool | `false` |

### Full Example

```yaml
---
name: pdf-processing
description: Extract text and tables from PDF files, fill forms, merge documents. Use when working with PDFs, forms, or document extraction.
allowed-tools: Read, Bash(python:*)
model: claude-sonnet-4-20250514
context: fork
hooks:
  PreToolUse:
    - matcher: "Bash"
      hooks:
        - type: command
          command: "./scripts/validate.sh"
---
```

## Invocation Methods

### 1. Automatic (Primary)

Claude matches user request to skill description:
```
User: "Extract text from this PDF"
Claude: [matches pdf-processing, asks to use it]
```

### 2. Slash Commands

If `user-invocable: true`:
```
/pdf-processing extract invoice.pdf
```

### 3. Skill Tool (Programmatic)

Claude invokes via Skill tool during conversations.

### 4. SDK

```typescript
const options = {
  setting_sources: ['user', 'project'],
  allowedTools: ['Skill', 'Read', 'Write', 'Bash']
};
```

## Description Writing

Description determines when Claude uses the skill. Include:
1. **What it does**: List specific capabilities
2. **When to use**: Include trigger terms

```yaml
# Good
description: Extract text and tables from PDFs, fill forms, merge documents. Use when working with PDF files or document extraction.

# Bad
description: Helps with documents
```

**Always write in third person** (injected into system prompt).

## Skills vs Slash Commands

| Feature | Skills | Slash Commands |
|---------|--------|----------------|
| Trigger | Automatic by Claude | Manual `/command` |
| Structure | Directory + SKILL.md | Single .md file |
| Files | Multiple supported | One only |

## Skills with Subagents

Subagents don't inherit skills. List explicitly:

```yaml
# .claude/agents/code-reviewer.md
---
name: code-reviewer
description: Review code for quality
skills: pr-review, security-check
---
```

## Common Patterns

### Simple Single-File

```yaml
---
name: generating-commit-messages
description: Generates clear commit messages from git diffs. Use when writing commits.
---

# Generating Commit Messages

1. Run `git diff --staged`
2. Suggest message with:
   - Summary under 50 chars
   - Detailed description
```

### With Scripts

```
pdf-processing/
├── SKILL.md
├── REFERENCE.md
└── scripts/
    └── fill_form.py
```

Scripts execute without loading code into context - only output consumes tokens.

### Tool Restriction

```yaml
---
name: safe-reader
description: Read files without making changes
allowed-tools: Read, Grep, Glob
---
```

### Forked Context

```yaml
---
name: code-analysis
description: Analyze code quality and generate reports
context: fork
agent: general-purpose
---
```

## Best Practices

1. Keep `SKILL.md` under 500 lines
2. Only add context Claude doesn't already know
3. Use progressive disclosure for large reference material
4. Use gerund naming: `processing-pdfs`, `analyzing-spreadsheets`
5. Bundle scripts for deterministic operations
