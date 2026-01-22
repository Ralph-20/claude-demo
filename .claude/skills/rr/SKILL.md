---
name: rr
description: >-
  Review response - analyze chat to provide skill improvement feedback.
  Use after running a skill to evaluate and suggest improvements.
version: 0.1.0
---

# Review Response (rr)

Analyze the current session to identify skill improvement opportunities.

## Instructions

### Step 0: Load Context (CRITICAL)

**First**, i file exists, read `.claude/skill-context.json` for captured skill context:
```json
{
  "skill_invoked": "skill-name",
  "transcript_path": "/path/to/session.jsonl",
  "user_request": "what user asked for",
  "timestamp": "ISO8601",
  "message_count": 15
}
```

If file exists, use it to identify:
- Which skill ran (`skill_invoked`)
- User's original request (`user_request`)
- Full transcript path for deeper analysis (`transcript_path`)

If file doesn't exist, fall back to Step 1.

Also check `.claude/last-skill-status.json` for success/failure status.

### Step 1: Identify Skill Usage

If no context file, review conversation to identify:
- Which skill(s) were invoked
- What the user asked for
- What outputs were produced

### Step 2: Launch Review Agents (parallel, background)

**Agent 1: Output Reviewer**
- `subagent_type`: `general-purpose`
- `run_in_background`: `true`

```
Review all outputs produced in this session (files, reports, responses).

For each issue found:
| Field | Value |
|-------|-------|
| What happened | Description |
| What should happen | Expected behavior |
| Skill gap | What instruction was missing/unclear |
| Priority | Critical / High / Medium / Low |

Focus on:
- Missing outputs or incomplete work
- Format issues
- Errors or failures
- User confusion points
```

**Agent 2: Skill Doc Analyzer**
- `subagent_type`: `general-purpose`
- `run_in_background`: `true`

```
Read the SKILL.md for the skill that was used in this session.
Compare actual behavior vs documented instructions.

Return:
| Instruction | Followed? | Gap/Issue |
|-------------|-----------|-----------|
| {instruction from SKILL.md} | Yes/No/Partial | {what went wrong} |
```

### Step 3: Synthesize Feedback

After agents complete, synthesize into improvement recommendations:

```markdown
## Skill Review: {skill-name}

### What Worked
- ...

### Issues Found
| Issue | Suggested Fix | Priority |
|-------|---------------|----------|
| ... | ... | ... |

### Proposed SKILL.md Changes
{Concrete edits to improve the skill}
```

### Step 4: Save Review

Write review to: `project-context/skill-tracking/reviews/{skill-name}-{timestamp}.md`

## Usage

Run `/rr` after any skill to analyze and improve it.
