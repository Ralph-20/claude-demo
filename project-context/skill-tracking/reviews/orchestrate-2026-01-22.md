# Skill Review: /orchestrate

**Date:** 2026-01-22
**Triggered by:** User request for Next.js 16 todo app with AI SDK

## Issues Found

| Issue | Root Cause | Fix Applied | Priority |
|-------|------------|-------------|----------|
| Next.js 15 suggested instead of 16 | Outdated version table in deep-researcher | Updated to "query MCP, never assume" | Critical |
| deep-researcher made 0 MCP calls | No mandatory requirement | Added "MINIMUM 2 MCP CALLS" section | Critical |
| nextjs-architect made 0 MCP calls | No mandatory requirement | Added "MINIMUM 2 MCP CALLS" section | Critical |
| research.md not written | No enforcement | Added "write BEFORE responding" to prompts | High |
| nextjs-plan.md not written | No enforcement | Added "write BEFORE responding" + verification step | High |

## Changes Made

### `.claude/agents/deep-researcher.md`
- Added "CRITICAL: MCP Tool Requirement" section requiring min 2 calls
- Updated version table to say "query MCP, never assume"
- Added "MUST write output" to constraints

### `.claude/agents/nextjs-architect.md`
- Added "CRITICAL: MCP Tool Requirement" section requiring min 2 calls
- Updated Phase 1 Research to mandate MCP calls
- Added "write plan FIRST, then respond" to output section

### `.claude/skills/orchestrate/SKILL.md`
- Added explicit "CRITICAL REQUIREMENTS" to all agent prompts
- Added "BEFORE responding" to all write instructions
- Added "Phase 1c: Verify Outputs" step to check files exist
- Re-run agent if file missing

## Verification

Next `/orchestrate` run should:
1. deep-researcher makes 2+ MCP calls
2. nextjs-architect makes 2+ MCP calls
3. All plan files written before agent responds
4. Uses Next.js 16+ (latest)
