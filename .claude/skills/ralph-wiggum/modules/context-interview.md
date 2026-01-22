# Context Interview Module

Questions to gather before generating a Ralph project.

---

## Interview Flow

### Step 1: Assess Initial Description

If user's initial description includes:
- Clear goal statement
- Scope/boundaries mentioned
- Technical details

→ Skip to confirmation, don't over-ask.

If vague (e.g., "add auth") → proceed with questions.

---

## Question Bank

### Core Questions (ask if needed)

| # | Question | Why Ask | Skip If |
|---|----------|---------|---------|
| 1 | "What's the end goal?" | Clarify vague requests | Goal is clear |
| 2 | "What existing code/files should I know about?" | Find integration points | User mentioned files |
| 3 | "Any constraints?" | Avoid wrong patterns | Constraints stated |
| 4 | "Which skills should tasks invoke?" | Enable skill integration | None applicable |
| 5 | "How many phases?" | Structure the work | Auto-detect works |

---

### Constraint Probes

If user mentions constraints, probe deeper:

| Constraint Type | Follow-up |
|-----------------|-----------|
| "No new deps" | "Any existing deps I should prefer?" |
| "Use existing X" | "Where is X located?" |
| "Don't touch Y" | "Should I work around Y or is it off-limits?" |
| "Must work with Z" | "Any specific Z version requirements?" |

---

### Skill Auto-Detection

Scan description for keywords → suggest skills:

| Keywords | Suggested Skill |
|----------|----------------|
| customer, health, report, QBR | `/pulse` |
| investigate, ticket, debug, error | `/investigate` |
| traffic, bot, DDoS, requests | `/traffic-analysis` |
| incident, outage, status | `/incidents` |
| UI, component, shadcn | `/brainstorming` first |

Example prompt:
> "I noticed you mentioned 'customer health' - should some tasks invoke `/pulse` for reports?"

---

## Interview Output

After interview, summarize:

```markdown
## Gathered Context

**Goal:** {clear goal statement}
**Scope:** {what's in/out}
**Constraints:** {list}
**Skills to use:** {list or "none"}
**Existing files:** {list or "none specified"}
**Phases:** {auto or specified}
```

Use this to populate PRD template.

---

## Skip Conditions

Skip interview entirely if initial prompt has:
- [ ] Goal statement (verb + object)
- [ ] At least one constraint OR "no constraints"
- [ ] File/dir references OR "new project"

Example that skips interview:
> "/ralph Add Stripe subscription billing to the existing payments/ module. No new UI, just API endpoints. Use existing auth middleware."

Example that needs interview:
> "/ralph Add payments"
