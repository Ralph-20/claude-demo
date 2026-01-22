# Next.js Todo App PRD

**Goal:** Simple todo app with CRUD operations using Next.js and localStorage
**Created:** 2026-01-21
**Status:** IN PROGRESS

---

## Constraints

- Next.js with TypeScript (use nextjs-architect agent for planning)
- localStorage for persistence
- Basic CRUD only (no due dates, categories, priorities)
- No existing code - greenfield

---

## Task Queue

### Phase 1: Setup

- [ ] **Task 1.1: Initialize Next.js project**
  - Run `npx create-next-app@latest todo-app --typescript --tailwind --app --no-src-dir`
  - Verify project runs with `npm run dev`
  - **Test:** `npm run dev` starts without errors, localhost:3000 loads

### Phase 2: Core Components

- [ ] **Task 2.1: Create Todo type and localStorage utils**
  - Create `types/todo.ts` with Todo interface (id, text, completed)
  - Create `lib/storage.ts` with getTodos, saveTodos, addTodo, deleteTodo, toggleTodo
  - **Test:** Import functions in a test file, verify no TS errors

- [ ] **Task 2.2: Create TodoItem component**
  - Create `components/TodoItem.tsx`
  - Display todo text with checkbox for completion toggle
  - Delete button
  - Props: todo, onToggle, onDelete
  - **Test:** Component renders without errors when imported

- [ ] **Task 2.3: Create AddTodo form component**
  - Create `components/AddTodo.tsx`
  - Input field + submit button
  - Props: onAdd callback
  - Clear input after submit
  - **Test:** Component renders without errors when imported

### Phase 3: Integration

- [ ] **Task 3.1: Build main page**
  - Wire up all components in `app/page.tsx`
  - Load todos from localStorage on mount
  - Handle add, toggle, delete operations
  - **Test:** Full CRUD flow works - add todo, toggle it, delete it, refresh page and data persists

### Phase 4: Polish

- [ ] **Task 4.1: Add basic styling**
  - Style components with Tailwind
  - Centered layout, clean spacing
  - Visual feedback for completed todos (strikethrough)
  - **Test:** App looks presentable, completed todos visually distinct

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
- npm/pnpm
- Next.js 14+
