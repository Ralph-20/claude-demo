# Chatbot App Architecture - Next.js 16

## Overview

Chatbot app using Next.js 16.1.4 + Vercel AI SDK v5. Server Components for initial state, Client Components for interactive chat, streaming via SSE.

## Tech Stack

- next@16.1.4 (App Router)
- pnpm
- ai@5.x + @ai-sdk/react + @ai-sdk/openai
- Vercel deployment

## Rendering Strategy

| Route | Strategy | Rationale |
|-------|----------|-----------|
| / | SSG | Static landing/redirect |
| /chat | Dynamic + Streaming | Real-time chat interaction |
| /chat/[id] | Dynamic | Load existing conversation |
| /api/chat | Route Handler | Streaming POST endpoint |

## Caching Strategy

| Data | Cache | Revalidation |
|------|-------|--------------|
| Chat messages | no-store | N/A - real-time |
| User session | no-store | N/A |
| Static assets | CDN | Immutable |

API route handler is not cached (POST method).

## Route Structure

```
app/
├── layout.tsx              # Root layout (Server)
├── page.tsx                # Landing/redirect to /chat (SSG)
├── chat/
│   ├── layout.tsx          # Chat layout - sidebar? (Server)
│   ├── page.tsx            # New chat (Server + Client boundary)
│   ├── loading.tsx         # Streaming fallback
│   ├── [id]/
│   │   ├── page.tsx        # Existing chat (Server + Client)
│   │   └── loading.tsx
│   └── _components/
│       ├── chat-client.tsx       # 'use client' - useChat hook
│       ├── message-list.tsx      # 'use client' - renders messages
│       ├── message-input.tsx     # 'use client' - input form
│       └── typing-indicator.tsx  # 'use client' - loading state
├── api/
│   └── chat/
│       └── route.ts        # POST handler - streamText
└── globals.css
```

## Server vs Client Component Boundaries

### Server Components (Default)
- `app/layout.tsx` - root HTML, providers
- `app/chat/layout.tsx` - chat page wrapper
- `app/chat/page.tsx` - fetches initial history, renders ChatClient
- `app/chat/[id]/page.tsx` - fetches conversation by ID

### Client Components ('use client')
- `chat-client.tsx` - useChat hook, manages state
- `message-list.tsx` - renders messages array, auto-scroll
- `message-input.tsx` - controlled input, send handler
- `typing-indicator.tsx` - animated loading dots

### Boundary Pattern
```tsx
// app/chat/page.tsx (Server)
import ChatClient from './_components/chat-client'

export default async function ChatPage() {
  // Optional: fetch initial data server-side
  return <ChatClient />
}

// app/chat/_components/chat-client.tsx (Client)
'use client'
import { useChat } from '@ai-sdk/react'
import { DefaultChatTransport } from 'ai'
// ...
```

## Streaming Architecture

```
User Input
    |
    v
[ChatClient] --POST--> [/api/chat/route.ts]
    |                        |
    |                        v
    |                   streamText(model, messages)
    |                        |
    |    <---SSE stream------+
    v
[MessageList] renders tokens as they arrive
```

### Key Points
1. `useChat` manages client state + streaming
2. `DefaultChatTransport` handles SSE connection
3. Route handler returns `result.toDataStreamResponse()`
4. Messages update reactively via hook

## API Route Implementation

```
app/api/chat/route.ts
- POST handler only (not cached)
- Accepts: { messages: Message[] }
- Returns: DataStreamResponse (SSE)
- Uses streamText from 'ai'
```

Route handler pattern:
```ts
export async function POST(req: Request) {
  const { messages } = await req.json()
  const result = streamText({ model, messages })
  return result.toDataStreamResponse()
}
```

## Data Flow

1. User loads `/chat` -> Server renders shell + ChatClient
2. ChatClient initializes useChat hook
3. User types message, presses Enter
4. sendMessage() POSTs to /api/chat
5. Server streams response via SSE
6. Hook updates messages array reactively
7. MessageList re-renders with new tokens

## Vercel Platform

- [x] Serverless Functions for /api/chat (streaming support)
- [x] Edge Network for static assets
- [ ] KV for chat history persistence (optional)
- [ ] Edge Middleware for auth (if needed)

## Implementation Phases

### Phase 1: Foundation
- [ ] Create route structure
- [ ] Root layout with base styling
- [ ] Basic page shells

### Phase 2: Chat Core
- [ ] /api/chat route handler with streamText
- [ ] ChatClient with useChat hook
- [ ] MessageList + MessageInput components

### Phase 3: Streaming UX
- [ ] loading.tsx for Suspense boundaries
- [ ] TypingIndicator during response
- [ ] Auto-scroll behavior
- [ ] Memoization for performance

### Phase 4: Polish
- [ ] Error handling (onError callback)
- [ ] Message persistence (optional)
- [ ] Chat history sidebar (optional)

## File Details

### /api/chat/route.ts
```ts
// POST only, dynamic by default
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

### chat-client.tsx
```tsx
'use client'
import { useChat } from '@ai-sdk/react'
import { DefaultChatTransport } from 'ai'

export default function ChatClient() {
  const { messages, sendMessage, isLoading } = useChat({
    transport: new DefaultChatTransport({ api: '/api/chat' }),
  })
  // ... render MessageInput + MessageList
}
```

## Sources

- [Next.js 16.1.4 Route Handlers](https://nextjs.org/docs/app/getting-started/route-handlers)
- [Next.js Streaming with Suspense](https://github.com/vercel/next.js/blob/canary/docs/01-app/03-api-reference/03-file-conventions/loading.mdx)
- [AI SDK useChat](https://ai-sdk.dev/docs/ai-sdk-ui/chatbot)
- [AI SDK Tool Calling](https://ai-sdk.dev/docs/ai-sdk-ui/chatbot-with-tool-calling)

## Open Questions

- persistence layer? KV, Postgres, or in-memory only
- auth required? affects middleware/layout
- tool calling needed? changes useChat config
- multi-model support? affects route handler
- chat history sidebar? affects layout structure
