---
name: ralph
description: Use when user wants to execute a multi-step project across multiple Claude sessions, needs batch task execution, or mentions "ralph wiggum pattern"
triggers:
  - "ralph"
  - "batch project"
  - "multi-session"
  - "ralph wiggum"
display_on_activation: |
  **SKILL ACTIVATED: `/ralph`**
  Multi-session batch execution scaffolding
---

# Ralph Wiggum Batch Execution Skill

Scaffolds a complete batch execution project that runs tasks one-per-session until complete.

## Overview

The Ralph Wiggum pattern breaks complex projects into small, independent tasks executed serially across fresh Claude sessions. Each session:
1. Reads context files
2. Picks ONE task
3. Implements + tests
4. Updates tracking
5. Exits

Benefits: stateless (no corruption), visible progress, interruptible, 3-strike failure abort.

---

## Workflow

### Phase 1: Context Interview

**Goal:** Gather enough context to generate a good PRD.

If initial description is detailed, skip to Phase 2. Otherwise ask:

```
1. "What's the end goal?" (if vague)
2. "What existing code/files should I know about?"
3. "Any constraints?" (deps, patterns, no-touch areas)
4. "Specific skills to use?" (e.g., /pulse, /investigate)
```

Use `modules/context-interview.md` for full question bank.

**Auto-detect skills:** Scan description for keywords:
- "customer report" / "health" → suggest `/pulse`
- "investigate" / "ticket" / "debug" → suggest `/investigate`
- "traffic" / "bot" / "DDoS" → suggest `/traffic-analysis`

---

### Phase 2: Task Decomposition

Break goal into phases and tasks using `modules/task-decomposition.md`.

**Rules:**
- Each task < 150k tokens (small, focused)
- ONE deliverable per task
- Include test/verification step
- Tasks are independent (no blocking)
- 3 subtasks max per task

**Task naming:** `Task {phase}.{num}: {Verb} {object}`
- Good: "Task 1.2: Create auth middleware"
- Bad: "Task 1.2: Auth stuff"

---

### Phase 3: Generate Files

Create `ralph-projects/{project-name}/` with:

| File | Source Template |
|------|-----------------|
| `prd.md` | `templates/prd.template.md` |
| `instructions.md` | `templates/instructions.template.md` |
| `running-summary.md` | `templates/summary.template.md` |
| `batch.sh` | `templates/batch.template.sh` |
| `logs/` | Empty directory |

**Variable substitution:** Replace `{variable}` in templates:
- `{project_name}` - kebab-case project name
- `{project_title}` - Human readable title
- `{goal}` - User's goal statement
- `{date}` - Current date (YYYY-MM-DD)
- `{constraints}` - From interview
- `{task_queue}` - Generated task list
- `{phase_table}` - Progress table rows

---

### Phase 4: Handoff

Display to user:

```
Created ralph-projects/{project-name}/
  - prd.md ({n} tasks across {m} phases)
  - instructions.md
  - running-summary.md
  - batch.sh

Review the PRD, then run:

  ./ralph-projects/{project-name}/batch.sh

Or run limited sessions:

  ./ralph-projects/{project-name}/batch.sh 3

To run single session:

  ./ralph-projects/{project-name}/batch.sh --once
```

---

## Quick Reference

| Phase | Action | Output |
|-------|--------|--------|
| 1. Interview | Ask clarifying questions | Context gathered |
| 2. Decompose | Break into tasks | Task list |
| 3. Generate | Create 4 files | `ralph-projects/{name}/` |
| 4. Handoff | Show run command | User runs batch.sh |

---

## Task Template

Each task in prd.md follows:

```markdown
- [ ] **Task {phase}.{num}: {Name}**
  - {Subtask or implementation detail}
  - {Another detail if needed}
  - **Test:** {How to verify - command or check}
  - **Skills:** {Optional: /skill-name if task should invoke}
```

---

## Common Mistakes

| Mistake | Fix |
|---------|-----|
| Tasks too large | Split by component/file/concern |
| Vague tests | Specific command or file check |
| Dependent tasks | Reorder or merge |
| Missing constraints | Re-interview |

---

## Resources

- `modules/context-interview.md` - Full question bank
- `modules/task-decomposition.md` - Sizing rules + examples
- `templates/` - All file templates
