---
model: opus
description: qqq
argument-hint: [arg1] [arg2]
allowed-tools: Task, TaskOutput, Bash, Glob, Grep, Read, Edit, Write, NotebookEdit, WebFetch, TodoWrite, WebSearch, KillShell, AskUserQuestion, Skill, EnterPlanMode, ExitPlanMode
context: fork # if you want this to run in a seperate agent
agent: general-purpose
disable-model-invocation: false
# below are options on what is supported in Prompt, Subagent, and Skill hooks
hooks:
  PreToolUse:
    - matcher: "Bash"
      hooks:
        - type: command
          command: "echo 'pre-hook'"
          once: true
  PostToolUse:
    - matcher: "Edit|Write"
      hooks:
        - type: command
          command: "echo 'post-hook'"
          once: true
  Stop:
    - hooks:
        - type: command
          command: "echo 'stop-hook'"
          once: true
---

# Purpose

qqq

## Variables

qqq

## Cadebase Structure

qqq

## Instructions

qqq

## Workflow

qqq

## Report

qqq

