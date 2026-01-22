# Chatbot Implementation Plan

## Stack

- Next.js 16.1.4 (App Router)
- Vercel AI SDK v5 (@ai-sdk/react, ai, @ai-sdk/openai)
- ShadCN/UI components
- pnpm

---

## Setup Commands

```bash
# 1. Create Next.js app
pnpm create next-app@latest chatbot --typescript --tailwind --app --src-dir=false

# 2. Install AI SDK
pnpm add ai @ai-sdk/react @ai-sdk/openai

# 3. Install ShadCN UI
pnpm dlx shadcn@latest init
pnpm dlx shadcn@latest add card button avatar scroll-area skeleton separator

# 4. Additional deps
pnpm add react-textarea-autosize react-markdown
```

---

## File Structure

```
app/
├── layout.tsx              # Root layout
├── page.tsx                # Redirect to /chat
├── globals.css
├── chat/
│   ├── layout.tsx          # Chat layout
│   ├── page.tsx            # New chat (Server)
│   ├── loading.tsx         # Suspense fallback
│   └── _components/
│       ├── chat-client.tsx       # 'use client' - useChat
│       ├── message-list.tsx      # Renders messages
│       ├── message-bubble.tsx    # User/assistant styling
│       ├── message-input.tsx     # Textarea + send
│       ├── typing-indicator.tsx  # Loading animation
│       └── markdown-renderer.tsx # Memoized markdown
└── api/
    └── chat/
        └── route.ts        # POST - streamText
```

---

## Implementation Steps

### Phase 1: Project Setup
1. Create Next.js 16 app
2. Install AI SDK + ShadCN
3. Configure env vars (OPENAI_API_KEY)
4. Init shadcn with components

### Phase 2: API Route
Create `/api/chat/route.ts`:
```ts
import { streamText } from 'ai'
import { openai } from '@ai-sdk/openai'

export async function POST(req: Request) {
  const { messages } = await req.json()
  const result = streamText({
    model: openai('gpt-4o'),
    messages,
  })
  return result.toDataStreamResponse()
}
```

### Phase 3: UI Components

**message-bubble.tsx** - User (right, primary bg) / Assistant (left, muted bg)

**message-list.tsx** - ScrollArea with messages + auto-scroll ref

**message-input.tsx** - Auto-resize textarea + send button

**typing-indicator.tsx** - Bouncing skeleton dots

**markdown-renderer.tsx** - Memoized react-markdown

**chat-client.tsx** - Combines all, uses `useChat` hook:
```tsx
'use client'
import { useChat } from '@ai-sdk/react'
import { DefaultChatTransport } from 'ai'

export function ChatClient() {
  const { messages, sendMessage, isLoading } = useChat({
    transport: new DefaultChatTransport({ api: '/api/chat' }),
  })
  // ...
}
```

### Phase 4: Pages

**app/chat/page.tsx**:
```tsx
import { ChatClient } from './_components/chat-client'

export default function ChatPage() {
  return <ChatClient />
}
```

**app/chat/loading.tsx**:
```tsx
export default function Loading() {
  return <div>Loading chat...</div>
}
```

---

## Component Design

### Card Layout
```
┌─────────────────────────────┐
│ CardHeader: "Chat"          │
├─────────────────────────────┤
│                             │
│  ScrollArea (messages)      │
│                             │
│  [User msg]          ──┐    │
│               ┌──[AI msg]   │
│  [User msg]          ──┐    │
│                             │
├─────────────────────────────┤
│ CardFooter: Input + Send    │
└─────────────────────────────┘
```

### Message Styling
- **User**: right-aligned, primary background, rounded-br-sm
- **Assistant**: left-aligned, muted background, rounded-bl-sm, markdown rendered

---

## Environment Variables

```env
OPENAI_API_KEY=sk-...
```

---

## Open Questions

- persistence? (in-memory vs KV)
- auth needed?
- dark mode toggle or system only?
- tool calling features?
