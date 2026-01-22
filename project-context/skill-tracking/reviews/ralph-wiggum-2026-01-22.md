# Skill Review: /ralph (Ralph Wiggum)

**Session:** 2026-01-22
**Request:** "create me a todo app with next that I can chat with via ai sdk"
**User Choices:** OpenAI, Basic CRUD, Natural language add

---

## What Worked

- Task naming follows convention (`Task 1.1: Initialize Next.js project`)
- Phases logical: Setup → Core → Integration → Polish
- Constraints captured user choices correctly
- 12 tasks reasonable scope
- All 4 files + logs/ dir created
- Variable substitution complete
- batch.sh made executable

---

## Issues Found

| Issue | Suggested Fix | Priority |
|-------|---------------|----------|
| **Vague tests** - "Component renders", "Looks good" | Add runnable commands: `npm test`, `curl localhost` | High |
| **Missing handoff format** - no "(12 tasks across 4 phases)" | Follow SKILL.md Phase 4 format exactly | High |
| **Task dependencies hidden** - 3.3 modifies 3.2's component | Merge 3.2+3.3 or add explicit "Requires: 3.2" note | Medium |
| **Pre-baked architecture decisions** - localStorage/streamText decided before work | Leave Architecture Decisions empty initially | Low |
| **Phase 4 tasks too big** - "Edge cases and cleanup" is 4 concerns | Split into separate tasks per concern | Medium |
| **Missing interview Qs** - didn't ask "existing files?" or "skills to use?" | Use full question bank from context-interview.md | Low |
| **No API key validation task** - Task 1.2 creates placeholder only | Add Task 1.3: Verify OpenAI key works | Medium |
| **instructions.md deviated** - removed Skill Invocations table, added custom section | Stick closer to template structure | Low |

---

## Proposed SKILL.md Changes

### 1. Add test specificity requirement to Phase 2

```markdown
**Rules:**
- Each task < 150k tokens
- ONE deliverable per task
- Include test/verification step **with runnable command**
- Tests must be verifiable: prefer `curl`, `npm test`, file existence checks
- Avoid subjective tests: "looks good", "renders correctly"
```

### 2. Add handoff format reminder

```markdown
### Phase 4: Handoff

Display to user **exactly**:

```
Created ralph-projects/{project-name}/
  - prd.md ({n} tasks across {m} phases)  ← include counts
  - instructions.md
  ...
```

### 3. Add dependency handling to task template

```markdown
- [ ] **Task {phase}.{num}: {Name}**
  - {Subtask}
  - **Test:** {runnable command}
  - **Requires:** {Task X.Y if dependent}  ← add this
  - **Skills:** {optional}
```

### 4. Note about Architecture Decisions

```markdown
running-summary.md should have empty Architecture Decisions initially:
<!-- Record significant decisions during implementation -->

Do NOT pre-populate decisions before work begins.
```

---

## Compliance Summary

| Phase | Score |
|-------|-------|
| 1. Context Interview | 3/5 Qs |
| 2. Task Decomposition | 5/6 rules |
| 3. Generate Files | 11/12 items |
| 4. Handoff | 3/4 items |
| Test Specificity | 8/12 runnable |

**Overall:** Solid execution with minor gaps in test specificity and handoff format.
