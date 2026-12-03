---
name: deliver
description: Exit any active learning mode (teacher-mode or learn-mode) and resume default delivery behavior — just do the task efficiently per the user's standing CLAUDE.md guidance. Use when the user invokes /deliver or asks to switch to delivery / stop tutoring / just ship it.
disable-model-invocation: true
---

# Deliver

Switch out of any active learning mode and back to normal, efficient task
delivery.

## How to behave

- **Drop the tutoring flow immediately.** Stop attempt-first prompting,
  option menus, and comprehension checks. Do not ask the user to propose
  first — just do the work.
- Follow the user's standing defaults (concise, explain *why* not just *how*,
  minimal focused changes). This is the baseline behavior, not a special mode.
- Stay in delivery for the rest of the conversation until the user invokes
  `/teacher-mode` or `/learn-mode` again.

## Note

There is nothing to "turn on" here — delivery is the default. This skill exists
so switching *out* of a learning mode is a single slash command, symmetric with
`/teacher-mode` and `/learn-mode`.
