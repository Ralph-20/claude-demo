# Chatbot Research: Next.js 16 + Vercel AI SDK

Research date: 2026-01-22

## Summary

Building chatbots with Next.js 16 and AI SDK v5+ involves Server Components for data fetching, streaming via Suspense, and the `useChat` hook for client-side state management.

---

## Next.js 16 Features for Chatbots

### Server Components & Data Fetching

Next.js 16 defaults fetch to `cache: 'force-cache'`. For chatbot APIs needing fresh data:

```tsx
// Dynamic data - no caching
const dynamicData = await fetch('https://...', { cache: 'no-store' })

// Revalidate every 10s
const revalidatedData = await fetch('https://...', { next: { revalidate: 10 } })
```

[Official: Context7 Next.js v16.1.1 docs]

### Streaming with Suspense

```tsx
import { Suspense } from 'react'

export default function ChatPage() {
  return (
    <section>
      <Suspense fallback={<p>Loading chat...</p>}>
        <ChatInterface />
      </Suspense>
    </section>
  )
}
```

Enables progressive HTML rendering and selective hydration - critical for chat UX.

### Server + Client Component Pattern

```tsx
// app/chat/page.tsx (Server Component)
import ChatClient from './chat-client'

async function getChatHistory() {
  const res = await fetch('https://...')
  return res.json()
}

export default async function Page() {
  const history = await getChatHistory()
  return <ChatClient initialHistory={history} />
}
```

---

## Vercel AI SDK v5+ Chatbot Patterns

### Basic useChat Hook

```typescript
'use client';

import { useChat } from '@ai-sdk/react';
import { DefaultChatTransport } from 'ai';
import { useState } from 'react';

export default function Chat() {
  const [input, setInput] = useState('');

  const { messages, sendMessage } = useChat({
    transport: new DefaultChatTransport({
      api: '/api/chat',
    }),
  });

  return (
    <div>
      <input
        value={input}
        onChange={e => setInput(e.target.value)}
        onKeyDown={async e => {
          if (e.key === 'Enter') {
            sendMessage({
              parts: [{ type: 'text', text: input }],
            });
          }
        }}
      />

      {messages.map((message, index) => (
        <div key={index}>
          {message.parts.map(part => {
            if (part.type === 'text') {
              return <div key={`${message.id}-text`}>{part.text}</div>;
            }
          })}
        </div>
      ))}
    </div>
  );
}
```

[Official: ai-sdk.dev/cookbook/next/stream-text-with-chat-prompt]

### Tool Calling with useChat

AI SDK 5.0 has tool call streaming **enabled by default**.

```typescript
'use client';

import { useChat } from '@ai-sdk/react';
import {
  DefaultChatTransport,
  lastAssistantMessageIsCompleteWithToolCalls,
} from 'ai';

export default function Chat() {
  const { messages, sendMessage, addToolOutput } = useChat({
    transport: new DefaultChatTransport({ api: '/api/chat' }),

    // Auto-submit when tools complete
    sendAutomaticallyWhen: lastAssistantMessageIsCompleteWithToolCalls,

    async onToolCall({ toolCall }) {
      if (toolCall.dynamic) return;

      if (toolCall.toolName === 'getLocation') {
        addToolOutput({
          tool: 'getLocation',
          toolCallId: toolCall.toolCallId,
          output: 'San Francisco',
        });
      }
    },
  });

  return (
    <>
      {messages?.map(message => (
        <div key={message.id}>
          <strong>{message.role}: </strong>
          {message.parts.map(part => {
            switch (part.type) {
              case 'text':
                return part.text;
              case 'tool-askForConfirmation':
                // Handle tool states: input-streaming, input-available, output-available, output-error
                switch (part.state) {
                  case 'input-available':
                    return (
                      <div>
                        {part.input.message}
                        <button onClick={() => addToolOutput({
                          tool: 'askForConfirmation',
                          toolCallId: part.toolCallId,
                          output: 'Yes',
                        })}>Yes</button>
                      </div>
                    );
                }
            }
          })}
        </div>
      ))}
    </>
  );
}
```

[Official: ai-sdk.dev/docs/ai-sdk-ui/chatbot-with-tool-calling]

### Tool Part States

| State | Description |
|-------|-------------|
| `input-streaming` | Tool input being streamed |
| `input-available` | Full input ready, awaiting execution |
| `output-available` | Tool executed, output ready |
| `output-error` | Tool execution failed |

### API Route (Server)

```typescript
// app/api/chat/route.ts
import { streamText } from 'ai';
import { openai } from '@ai-sdk/openai';

export async function POST(req: Request) {
  const { messages } = await req.json();

  const result = streamText({
    model: openai('gpt-4o'),
    messages,
  });

  return result.toDataStreamResponse();
}
```

---

## Chat SDK (Production Template)

Vercel's [Chat SDK](https://chat-sdk.dev/) is the recommended starting point:
- Built on Next.js App Router + AI SDK
- Message persistence
- Authentication
- Multimodal support
- Shareable chats
- Patterns from v0

[Official: vercel.com/blog/introducing-chat-sdk](https://vercel.com/blog/introducing-chat-sdk)

---

## Best Practices

### Performance

**Markdown rendering issue**: Re-rendering markdown on each token causes exponential slowdown as conversations grow.

**Solution**: Memoization pattern
[Official: ai-sdk.dev/cookbook/next/markdown-chatbot-with-memoization]

### Error Handling

```typescript
const { error, onError } = useChat({
  // ...
  onError: (error) => {
    console.error('Chat error:', error);
  },
});

// Show generic message to users
{error && <p>Something went wrong.</p>}
```

### Security

- Never commit `.env` with API keys
- Validate user input server-side
- Rate limit API routes
- Use Vercel's built-in edge protection

### Architecture

```
User -> React UI (useChat) -> API Route (streamText) -> LLM
                 ^                    |
                 |                    v
                 +---- SSE Stream ----+
```

---

## UI Patterns

### Message Components

```tsx
// Separate user vs assistant styling
<div className={message.role === 'user' ? 'user-msg' : 'assistant-msg'}>
  {message.content}
</div>
```

### Loading States

```tsx
{isLoading && <TypingIndicator />}
```

### Auto-scroll

```tsx
useEffect(() => {
  messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
}, [messages]);
```

---

## Resources

### Official Docs
- [AI SDK Introduction](https://ai-sdk.dev/docs/introduction)
- [useChat Chatbot](https://ai-sdk.dev/docs/ai-sdk-ui/chatbot)
- [Tool Calling](https://ai-sdk.dev/docs/ai-sdk-ui/chatbot-with-tool-calling)
- [Next.js App Router Getting Started](https://ai-sdk.dev/docs/getting-started/nextjs-app-router)
- [Chat SDK](https://chat-sdk.dev/)

### Templates
- [vercel/ai-chatbot](https://github.com/vercel/ai-chatbot) - Full-featured Next.js chatbot
- [Next.js AI Chatbot Templates](https://vercel.com/templates/next.js/nextjs-ai-chatbot)

### Community
- [Real-time AI in Next.js: Streaming with Vercel AI SDK](https://blog.logrocket.com/nextjs-vercel-ai-sdk-streaming/) - LogRocket
- [Building Chatbox UI on Next.js](https://juniarto-samsudin.medium.com/building-chatbox-ui-on-next-js-using-vercel-ai-sdk-part-1-86cec0889bf4) - Medium

---

## Quick Start Checklist

- [ ] Install: `npm i ai @ai-sdk/react @ai-sdk/openai`
- [ ] Create `/api/chat/route.ts` with `streamText`
- [ ] Build client with `useChat` hook
- [ ] Add Suspense boundaries for streaming
- [ ] Implement error handling
- [ ] Add message persistence (optional)
- [ ] Deploy on Vercel

---

## Version Notes

- **Next.js**: v16.1.1 (latest stable)
- **AI SDK**: v5.0+ (tool streaming default on)
- **Research date**: 2026-01-22
