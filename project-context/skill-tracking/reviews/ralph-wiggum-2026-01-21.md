# Skill Review: /ralph-wiggum

**Session:** Todo app with Next.js
**Date:** 2026-01-21
**User request:** "use next agent"

---

## What Worked
- Task decomposition proper size/scope
- File generation (4 files created correctly)
- Variable substitution working
- Test specifications on all tasks
- Phase organization (Setup/Core/Integration/Polish)

## Issues Found

| Issue | Suggested Fix | Priority |
|-------|---------------|----------|
| User said "use nextjs-architect" but no tasks invoke it | Add `**Agent:**` field to tasks, similar to existing `**Skills:**` | **HIGH** |
| Constraint captured ("use nextjs-architect agent") but not operationalized | When constraint mentions agent, auto-add architecture planning task | **HIGH** |
| No agent auto-detection (only skill detection exists) | Add agent keyword detection to context-interview.md | **HIGH** |
| instructions.md skill table missing available agents | Add nextjs-architect, shadcn-implementer etc to table | **MEDIUM** |
| batch.sh prompt doesn't mention agents | Add "If task specifies Agent:, invoke it" to prompt | **MEDIUM** |

---

## Proposed SKILL.md Changes

### 1. Add Agent field to task template

```markdown
- [ ] **Task {phase}.{num}: {Name}**
  - {Subtask}
  - **Test:** {verification}
  - **Skills:** {optional: /skill-name}
  - **Agent:** {optional: agent-name}
```

### 2. Add to context-interview.md

```markdown
### Agent Auto-Detection

| Keywords | Suggested Agent |
|----------|----------------|
| next, next.js, nextjs, app router | nextjs-architect |
| shadcn, ui components, tailwind | shadcn-implementer |
| vercel, deploy, domain | vercel-ops |
```

### 3. Update instructions.template.md

Add to Skill Invocations section:
```markdown
## Agent Invocations

If task specifies `Agent: agent-name`, invoke Task tool:
| Agent | When to Use |
|-------|------------|
| `nextjs-architect` | Architecture planning for Next.js |
| `shadcn-implementer` | UI component implementation |
| `vercel-ops` | Deployment and platform tasks |
```

### 4. Update batch.template.sh prompt

```bash
PROMPT="Read ralph-projects/{project_name}/instructions.md and execute.
Pick first unchecked task from prd.md, implement it, TEST IT,
update all tracking files, then exit.
If task specifies Agent:, invoke that agent via Task tool.
Do not ask questions - proceed automatically."
```

---

## Root Cause

Skill has **skill integration** (`**Skills:** /pulse`) but lacks parallel **agent integration** pattern. User's request fell into a gap.
