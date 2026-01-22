# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Purpose

Demo repo for showcasing Claude Code skills, agents, and MCP context isolation.

## MCPs

Available: context7, glean, linear, nextjs, vercel
WIP: github

## Skills (use via Skill tool)

| Skill | When to use |
|-------|-------------|
| `/explain-code` | user asks "how does this work?", wants code explained with diagrams/analogies |
| `/dr` | deep research on Vercel ecosystem, AI SDK, Next.js docs |
| `/linear` | fetch tickets, update status, triage, EOD summaries, create worktrees from ticket IDs |
| `/csv-report` | user asks for CSV output, file reports, structured data export |
| `/rr` | after running any skill, get feedback on skill usage quality |

## Agents (use via Task tool with subagent_type)

| Agent | When to use |
|-------|-------------|
| `shadcn-architect` | UI planning - design component hierarchies, pick ShadCN components/blocks. Research only, no code. |
| `shadcn-implementer` | UI implementation - after architect plan exists in `.claude/doc/<feature>/plan.md` |
| `nextjs-architect` | Next.js app architecture planning. Research only, outputs to `docs/plans/{goal}/` |
| `vercel-ops` | Deployments, build failures, domain availability, logs, Vercel platform questions |
| `deep-researcher` | Comprehensive answers from Vercel/AI SDK official docs + community sources |
| `claude-code-guide` | Questions about Claude Code CLI, Agent SDK, Claude API usage |
| `scrum-planner` | Feature breakdown, sprint planning, user stories, task organization |
| `Explore` | Codebase exploration - find files, search code, understand architecture |
| `Plan` | Implementation strategy - design plans, identify critical files, architectural tradeoffs |

## Agent Chaining

Agents can spawn subagents. Common patterns:
- `shadcn-architect` → `shadcn-implementer` (plan then build UI)
- `scrum-planner` → `Plan` → implementation (break down → design → code)
- `Explore` → `Plan` (understand codebase → design changes)

## Key Demo Concept

Context isolation: main Claude window can have MCPs disabled while subagents retain access in their own context. Shows how to keep main context clean while delegating specialized tool access.

## Structure

```
.claude/skills/    - custom skills
docs/              - demo planning
```
