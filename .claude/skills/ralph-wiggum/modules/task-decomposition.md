# Task Decomposition Module

How to break a goal into small, independent tasks.

---

## Core Principle

**Each task must complete in ONE session using < 150k tokens.**

This means:
- Read context + implement + test + update tracking < 150k tokens
- Practical limit: ~50-100 lines of code per task
- One file or one component focus

---

## Task Sizing Rules

### Task is TOO BIG if:

| Signal | Example | Fix |
|--------|---------|-----|
| Multiple files across dirs | "Update API and frontend" | Split by layer |
| "and" in description | "Create model and migration and seed" | 3 separate tasks |
| Research + implement | "Figure out auth and implement it" | Research task → impl task |
| Create + test | "Write component and tests" | Can combine if small |
| Multiple features | "Add login, logout, and password reset" | 3 tasks |

### Task is RIGHT SIZE if:

- Single verb: Create, Update, Add, Fix, Configure
- Single target: one file, one function, one component
- Clear done state: "file exists", "test passes", "endpoint returns 200"

---

## Task Structure

```markdown
- [ ] **Task {phase}.{num}: {Verb} {target}**
  - {Implementation detail 1}
  - {Implementation detail 2 - optional}
  - {Implementation detail 3 - optional, max 3}
  - **Test:** {specific verification}
  - **Skills:** {optional: /skill-name}
```

### Naming Convention

| Pattern | Example |
|---------|---------|
| Create {thing} | Create user model |
| Add {feature} to {target} | Add validation to signup form |
| Configure {tool} | Configure ESLint rules |
| Update {target} for {reason} | Update API routes for new auth |
| Fix {issue} in {location} | Fix null check in user service |
| Test {component} | Test payment webhook handler |

---

## Phase Organization

Group tasks into phases by dependency/theme:

| Phase Type | Contains |
|------------|----------|
| Setup | Config, deps, scaffolding |
| Core | Main feature implementation |
| Integration | Connecting components |
| Polish | Tests, docs, edge cases |

### Example Phase Structure

```markdown
### Phase 1: Setup
- [ ] Task 1.1: Configure project deps
- [ ] Task 1.2: Create database schema

### Phase 2: Core Implementation
- [ ] Task 2.1: Create user model
- [ ] Task 2.2: Create auth service
- [ ] Task 2.3: Create login endpoint

### Phase 3: Integration
- [ ] Task 3.1: Connect auth to middleware
- [ ] Task 3.2: Add auth to protected routes

### Phase 4: Testing
- [ ] Task 4.1: Test auth flow e2e
- [ ] Task 4.2: Test edge cases
```

---

## Test Specifications

Every task needs a test. Types:

| Test Type | When to Use | Example |
|-----------|-------------|---------|
| Command | Code runs | `npx tsx script.ts` exits 0 |
| File check | File created | `ls path/to/file` exists |
| Grep | Content exists | `grep "export" file.ts` matches |
| HTTP | Endpoint works | `curl localhost:3000/api` returns 200 |
| Unit test | Logic correct | `npm test -- auth.test.ts` passes |
| Manual | Visual check | "Component renders in browser" |

### Test Phrasing

```markdown
**Test:** `npm run build` completes without errors
**Test:** `curl -X POST localhost:3000/api/login` returns 200
**Test:** File `src/models/user.ts` exports User type
**Test:** Running `npm test` shows auth tests pass
```

---

## Skill Integration

If task should invoke a skill, add Skills line:

```markdown
- [ ] **Task 3.2: Generate customer health report**
  - Run PULSE for customer team_abc123
  - Save report to reports/
  - **Test:** Report file exists with health score
  - **Skills:** /pulse
```

Auto-detect from task content:

| Task Content | Skill |
|--------------|-------|
| "customer report", "health score" | /pulse |
| "investigate ticket", "debug issue" | /investigate |
| "analyze traffic", "check for bots" | /traffic-analysis |

---

## Decomposition Examples

### Example 1: "Add user authentication"

**Bad** (too big):
```markdown
- [ ] **Task 1: Add user authentication**
  - Create user model, auth service, login/logout endpoints, middleware, tests
```

**Good** (decomposed):
```markdown
### Phase 1: Setup
- [ ] **Task 1.1: Create user database schema**
  - Add users table with email, password_hash, created_at
  - **Test:** Migration runs without error

- [ ] **Task 1.2: Create User model**
  - TypeScript interface + Drizzle schema
  - **Test:** `npx tsx -e "import { User } from './src/models/user'"` works

### Phase 2: Auth Service
- [ ] **Task 2.1: Create password hashing utils**
  - hashPassword and verifyPassword functions
  - **Test:** Unit test passes for hash/verify round-trip

- [ ] **Task 2.2: Create auth service**
  - login(email, password) and createUser(email, password)
  - **Test:** Unit test passes for both functions

### Phase 3: API
- [ ] **Task 3.1: Create POST /api/auth/login**
  - Accepts email/password, returns JWT
  - **Test:** `curl -X POST localhost:3000/api/auth/login` with valid creds returns token

- [ ] **Task 3.2: Create POST /api/auth/register**
  - Creates user, returns JWT
  - **Test:** `curl -X POST localhost:3000/api/auth/register` creates user

### Phase 4: Middleware
- [ ] **Task 4.1: Create auth middleware**
  - Verify JWT, attach user to request
  - **Test:** Protected route returns 401 without token, 200 with token
```

---

## Dependency Handling

Tasks should be independent, but if order matters:

1. **Implicit ordering**: Tasks in earlier phases complete first
2. **Explicit note**: Add "Requires: Task X.Y" if critical
3. **Merge if tight**: If A absolutely needs B, combine into one task

**Avoid:**
- Circular dependencies
- Blocking chains longer than 2 tasks
- Tasks that "prepare" for other tasks (just do the work)
