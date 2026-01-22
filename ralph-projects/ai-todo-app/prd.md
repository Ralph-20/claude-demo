# AI Todo App PRD

**Goal:** Build a Next.js todo app with AI-powered natural language input using AI SDK + OpenAI
**Created:** 2026-01-22
**Status:** IN PROGRESS

---

## Constraints

- Next.js App Router (latest)
- AI SDK for chat/completions
- OpenAI provider (gpt-4o-mini for cost)
- localStorage for todo persistence (no DB)
- Basic CRUD: add, edit, delete, toggle complete
- AI parses natural language → structured todo
- Tailwind for styling
- TypeScript throughout

---

## Task Queue

### Phase 1: Project Setup

- [ ] **Task 1.1: Initialize Next.js project**
  - `npx create-next-app@latest ai-todo-app --typescript --tailwind --app --src-dir --no-eslint`
  - Remove boilerplate from page.tsx
  - **Test:** `pnpm dev` runs on localhost:3000

- [ ] **Task 1.2: Install AI SDK dependencies**
  - `pnpm add ai @ai-sdk/openai`
  - Create `.env.local` with `OPENAI_API_KEY=your-key-here`
  - Add `.env.local` to `.gitignore` if not present
  - **Test:** Dependencies in package.json

### Phase 2: Todo Core

- [ ] **Task 2.1: Create todo types and store**
  - Create `src/lib/types.ts` with Todo interface (id, text, completed, createdAt, dueDate?, priority?)
  - Create `src/lib/store.ts` with localStorage CRUD helpers
  - **Test:** Import types without error

- [ ] **Task 2.2: Build todo list component**
  - Create `src/components/todo-list.tsx`
  - Display todos with checkbox, text, delete button
  - Wire up toggle complete and delete
  - **Test:** Component renders static todos

- [ ] **Task 2.3: Build manual todo input**
  - Create `src/components/todo-input.tsx`
  - Simple text input + add button
  - Calls store.addTodo()
  - **Test:** Can add todo via form

- [ ] **Task 2.4: Integrate todo UI on main page**
  - Update `src/app/page.tsx`
  - Use useState + useEffect for todo state
  - Load from localStorage on mount
  - Save on change
  - **Test:** Todos persist across refresh

### Phase 3: AI Chat Integration

- [ ] **Task 3.1: Create AI route handler**
  - Create `src/app/api/chat/route.ts`
  - Use AI SDK streamText with OpenAI
  - System prompt: parse natural language todo, return JSON {text, dueDate?, priority?}
  - **Test:** POST to /api/chat returns streamed response

- [ ] **Task 3.2: Build chat input component**
  - Create `src/components/ai-input.tsx`
  - Textarea with send button
  - Use AI SDK useChat hook
  - Display AI response
  - **Test:** Can send message, see response

- [ ] **Task 3.3: Parse AI response to todo**
  - Modify ai-input to extract JSON from AI response
  - Auto-create todo from parsed response
  - Show parsing status/errors
  - **Test:** "buy milk tomorrow" creates todo with text="buy milk", dueDate=tomorrow

- [ ] **Task 3.4: Polish chat UX**
  - Loading state while AI responds
  - Clear input after successful parse
  - Show created todo confirmation
  - Handle errors gracefully
  - **Test:** Full flow works: type → AI parses → todo appears in list

### Phase 4: Final Polish

- [ ] **Task 4.1: Style and layout**
  - Two-column or stacked layout: todos left/top, AI chat right/bottom
  - Clean Tailwind styling
  - Mobile responsive
  - **Test:** Looks good on mobile + desktop

- [ ] **Task 4.2: Edge cases and cleanup**
  - Handle empty input
  - Handle AI parse failures
  - Add placeholder states
  - Test localStorage quota
  - **Test:** No console errors, graceful failures

---

## Metrics

| Metric | Target | Notes |
|--------|--------|-------|
| Task completion | All tasks pass tests | Each task verified before marking done |
| Session success rate | >80% | Track in running-summary.md |

---

## Acceptance Criteria

Task is complete when:
1. Implementation code written
2. Test executed and passed
3. `running-summary.md` updated
4. Task marked `[x]` in this file with date

---

## Dependencies

- Node.js 18+
- pnpm (or npm)
- OpenAI API key
