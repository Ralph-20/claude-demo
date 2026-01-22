# {project_title} - Session Instructions

You are executing ONE task from the project queue. Follow these steps exactly.

---

## On Session Start

1. Read this file (`instructions.md`)
2. Read `prd.md` - find the FIRST unchecked `- [ ]` task
3. Read `running-summary.md` - understand what's been done
4. If no unchecked tasks remain, output "All tasks complete" and exit

---

## Task Execution (4 Steps)

### Step 1: Understand
- Read the task description and subtasks
- Identify files to create/modify
- Note the test criteria
- If task references a skill (e.g., `/pulse`), prepare to invoke it

### Step 2: Implement
- Write code / make changes
- Keep changes focused on THIS task only
- Do not refactor unrelated code
- Do not add features beyond task scope

### Step 3: Test
- Run the test specified in the task
- If test fails, fix and re-test
- Do NOT mark complete until test passes
- Document test output

### Step 4: Update Tracking Files

**Update `prd.md`:**
- Change `- [ ]` to `- [x]` for the task
- Add date: `- [x] **Task 1.1: Name** ({date})`

**Update `running-summary.md`:**
- Add session entry at TOP of "Session Log" section
- Update "Progress" table counts
- Add row to "Test Results" table
- Add row to "Files Modified" table

---

## On Session End

Output exactly:

```
Task complete: {task name}. Test: PASS. Key: {one sentence summary}
```

If blocked:

```
Task blocked: {task name}. Blocker: {description}. Suggestion: {what to do}
```

---

## Rules

1. **ONE task per session** - do not start another task
2. **TEST before marking done** - untested = incomplete
3. **Update BOTH tracking files** - prd.md AND running-summary.md
4. **Exit after completion** - do not continue to next task
5. **If blocked, exit immediately** - don't force a broken solution

---

## Skill Invocations

If a task specifies `Skills: /skill-name`, invoke that skill as part of the task:

| Skill | When to Use |
|-------|------------|
| `/pulse` | Customer health reports |
| `/investigate` | Ticket investigation |
| `/traffic-analysis` | Bot/traffic analysis |

---

## Key Files

| File | Purpose |
|------|---------|
| `prd.md` | Task queue - mark tasks complete here |
| `running-summary.md` | Session history + progress tracking |
| `instructions.md` | This file - workflow rules |
| `logs/` | Session output logs (written by batch.sh) |
