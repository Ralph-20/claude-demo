---
name: dr
description: Deep research - validate ideas/plans against Vercel docs + community sources
version: 0.1.0
allowed-tools: Task
---

# /dr - Deep Research Skill

Invokes the `deep-researcher` agent for Vercel ecosystem research.

## Usage

- `/dr <query>` - research specific topic
- `/dr` - analyze current chat, validate technical claims

## Instructions

### With Arguments

When invoked with a query (e.g., `/dr how does streaming work in AI SDK`):

1. Use the Task tool to invoke `deep-researcher` agent with the query
2. Set `run_in_background: true` for long research
3. Agent runs 5 parallel searches and returns synthesized findings

### Without Arguments

When invoked without query (just `/dr`):

1. Review conversation history
2. Identify technical claims/plans needing validation
3. Extract key questions to verify
4. Use Task tool to invoke `deep-researcher` with those questions
5. Return assessment: what's sound, what needs adjustment
