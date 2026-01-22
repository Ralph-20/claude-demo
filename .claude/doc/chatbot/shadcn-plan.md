# Chatbot UI Architecture - ShadCN/UI Plan

## Overview

Chat interface using ShadCN/UI components. Integrates with AI SDK v5 `useChat` hook. Responsive, accessible, streaming-ready.

---

## Component Hierarchy

```
ChatPage (Server)
└── ChatClient ('use client')
    ├── Card (container)
    │   ├── CardHeader
    │   │   └── Chat title/status
    │   ├── CardContent
    │   │   └── ScrollArea
    │   │       └── MessageList
    │   │           ├── MessageBubble (user)
    │   │           │   └── Avatar + content
    │   │           └── MessageBubble (assistant)
    │   │               └── Avatar + Markdown content
    │   └── CardFooter
    │       └── MessageInput
    │           └── InputGroup + Textarea + Button
    └── TypingIndicator (conditional)
```

---

## Components to Install

```bash
pnpm dlx shadcn@latest add card button avatar scroll-area skeleton input-group separator
```

### Additional dependencies

```bash
pnpm add react-textarea-autosize react-markdown
```

---

## Component Breakdown

### 1. Card (Chat Container)

**Why**: Provides structured container with header/content/footer sections. Perfect for chat window boundaries.

**Import**:
```tsx
import {
  Card,
  CardContent,
  CardFooter,
  CardHeader,
  CardTitle,
} from "@/components/ui/card"
```

**Usage**:
```tsx
<Card className="flex h-[600px] w-full max-w-2xl flex-col">
  <CardHeader className="border-b">
    <CardTitle>Chat</CardTitle>
  </CardHeader>
  <CardContent className="flex-1 overflow-hidden p-0">
    {/* ScrollArea with messages */}
  </CardContent>
  <CardFooter className="border-t p-4">
    {/* Input area */}
  </CardFooter>
</Card>
```

---

### 2. ScrollArea (Message Container)

**Why**: Custom scrollbar, smooth scrolling, virtualization-ready. Essential for long message lists.

**Import**:
```tsx
import { ScrollArea } from "@/components/ui/scroll-area"
```

**Usage**:
```tsx
<ScrollArea className="h-full">
  <div className="flex flex-col gap-4 p-4">
    {messages.map(msg => <MessageBubble key={msg.id} message={msg} />)}
    <div ref={messagesEndRef} /> {/* auto-scroll anchor */}
  </div>
</ScrollArea>
```

---

### 3. Avatar (User/Assistant Identity)

**Why**: Visual distinction between user and assistant. Supports images + fallback initials.

**Import**:
```tsx
import { Avatar, AvatarFallback, AvatarImage } from "@/components/ui/avatar"
```

**Usage**:
```tsx
// User avatar
<Avatar className="size-8">
  <AvatarImage src={user?.image} />
  <AvatarFallback>U</AvatarFallback>
</Avatar>

// Assistant avatar
<Avatar className="size-8">
  <AvatarFallback className="bg-primary text-primary-foreground">AI</AvatarFallback>
</Avatar>
```

---

### 4. InputGroup + Textarea (Message Input)

**Why**: Combines auto-resize textarea with send button. Clean chat input pattern.

**Import**:
```tsx
import {
  InputGroup,
  InputGroupAddon,
  InputGroupButton,
} from "@/components/ui/input-group"
import TextareaAutosize from "react-textarea-autosize"
```

**Usage**:
```tsx
<InputGroup>
  <TextareaAutosize
    data-slot="input-group-control"
    className="flex field-sizing-content min-h-10 w-full resize-none rounded-md bg-transparent px-3 py-2 text-sm outline-none"
    placeholder="Type a message..."
    value={input}
    onChange={(e) => setInput(e.target.value)}
    onKeyDown={handleKeyDown}
    maxRows={4}
  />
  <InputGroupAddon align="block-end">
    <InputGroupButton
      onClick={handleSend}
      disabled={!input.trim() || isLoading}
      variant="default"
      size="sm"
    >
      <SendIcon className="size-4" />
    </InputGroupButton>
  </InputGroupAddon>
</InputGroup>
```

---

### 5. Button (Actions)

**Why**: Send button, retry, copy, etc.

**Import**:
```tsx
import { Button } from "@/components/ui/button"
```

**Variants needed**:
- `default` - primary send button
- `ghost` - secondary actions (copy, retry)
- `outline` - stop generation

---

### 6. Skeleton (Loading States)

**Why**: Typing indicator, initial load placeholder.

**Import**:
```tsx
import { Skeleton } from "@/components/ui/skeleton"
```

**Usage - Typing Indicator**:
```tsx
function TypingIndicator() {
  return (
    <div className="flex items-center gap-2">
      <Avatar className="size-8">
        <AvatarFallback>AI</AvatarFallback>
      </Avatar>
      <div className="flex gap-1">
        <Skeleton className="size-2 animate-bounce rounded-full" />
        <Skeleton className="size-2 animate-bounce rounded-full [animation-delay:0.2s]" />
        <Skeleton className="size-2 animate-bounce rounded-full [animation-delay:0.4s]" />
      </div>
    </div>
  )
}
```

---

## File Structure

```
app/chat/_components/
├── chat-client.tsx          # Main client component with useChat
├── message-list.tsx         # Renders message array
├── message-bubble.tsx       # Single message (user/assistant styling)
├── message-input.tsx        # InputGroup with textarea
├── typing-indicator.tsx     # Loading dots animation
└── markdown-renderer.tsx    # Memoized markdown for assistant messages
```

---

## Message Bubble Styling

### User Message (right-aligned)
```tsx
<div className="flex items-start gap-3 justify-end">
  <div className="bg-primary text-primary-foreground max-w-[80%] rounded-2xl rounded-br-sm px-4 py-2">
    {message.content}
  </div>
  <Avatar className="size-8">
    <AvatarFallback>U</AvatarFallback>
  </Avatar>
</div>
```

### Assistant Message (left-aligned)
```tsx
<div className="flex items-start gap-3">
  <Avatar className="size-8">
    <AvatarFallback className="bg-muted">AI</AvatarFallback>
  </Avatar>
  <div className="bg-muted max-w-[80%] rounded-2xl rounded-bl-sm px-4 py-2">
    <MarkdownRenderer content={message.content} />
  </div>
</div>
```

---

## State Management

### useChat hook integration
```tsx
'use client'
import { useChat } from '@ai-sdk/react'
import { DefaultChatTransport } from 'ai'

export function ChatClient() {
  const { messages, sendMessage, isLoading, error } = useChat({
    transport: new DefaultChatTransport({ api: '/api/chat' }),
  })

  // Auto-scroll on new messages
  const messagesEndRef = useRef<HTMLDivElement>(null)
  useEffect(() => {
    messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' })
  }, [messages])

  return (...)
}
```

---

## Streaming States

| State | UI |
|-------|------|
| Idle | Input enabled, no indicator |
| Loading (no content yet) | TypingIndicator, input disabled |
| Streaming | Show partial content, input disabled |
| Error | Error message, retry button |
| Complete | Input enabled |

---

## Responsive Layout

```tsx
// Full-height on mobile, centered card on desktop
<div className="flex min-h-screen items-center justify-center p-4">
  <Card className="flex h-[calc(100vh-2rem)] w-full flex-col md:h-[600px] md:max-w-2xl">
    ...
  </Card>
</div>
```

---

## Accessibility

- [ ] `aria-live="polite"` on message list for screen readers
- [ ] `aria-label` on send button
- [ ] Focus management: return focus to input after send
- [ ] Keyboard: Enter to send, Shift+Enter for newline
- [ ] Skip link to message input for keyboard users

---

## Markdown Rendering

Use memoization pattern per AI SDK docs to prevent re-render slowdown:

```tsx
import { memo } from 'react'
import ReactMarkdown from 'react-markdown'

export const MarkdownRenderer = memo(function MarkdownRenderer({
  content
}: {
  content: string
}) {
  return (
    <ReactMarkdown
      className="prose prose-sm dark:prose-invert max-w-none"
      components={{
        pre: ({ children }) => (
          <pre className="overflow-x-auto rounded-md bg-muted p-3">
            {children}
          </pre>
        ),
        code: ({ children }) => (
          <code className="rounded bg-muted px-1 py-0.5">{children}</code>
        ),
      }}
    >
      {content}
    </ReactMarkdown>
  )
})
```

---

## Implementation Order

1. **Install components**: Run shadcn add command + npm deps
2. **Create message-bubble.tsx**: Static message display with user/assistant variants
3. **Create message-list.tsx**: Map messages array, include auto-scroll ref
4. **Create typing-indicator.tsx**: Skeleton-based loading animation
5. **Create markdown-renderer.tsx**: Memoized markdown component
6. **Create message-input.tsx**: InputGroup with textarea + send button
7. **Create chat-client.tsx**: Combine all, integrate useChat hook
8. **Update page.tsx**: Server component wrapper with Suspense

---

## Props/Types

```tsx
// Message type from AI SDK
interface Message {
  id: string
  role: 'user' | 'assistant'
  content: string
  parts?: MessagePart[]
}

// MessageBubble props
interface MessageBubbleProps {
  message: Message
  isStreaming?: boolean
}

// MessageInput props
interface MessageInputProps {
  value: string
  onChange: (value: string) => void
  onSend: () => void
  disabled?: boolean
}
```

---

## Open Questions

- dark mode support - use CSS vars or explicit toggle?
- copy message button - include per-message or only on hover?
- message timestamps - show inline or on hover?
- empty state - what to show before first message?
- error retry - per-message or global retry button?
