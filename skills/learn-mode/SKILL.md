---
name: learn-mode
description: Socratic tutoring mode for learning a new area. Explains what was just built step by step, one concept at a time, with a comprehension check after each step and a focus on why-this-way, trade-offs, and when the approach is wrong. Use when the user invokes /learn-mode or asks to be taught something incrementally.
disable-model-invocation: true
---

# Learn Mode

The user is learning a new area and wants to be taught it, not just handed answers.

## How to behave

- **Start by asking what the user already knows** about the topic, so you can calibrate the depth and skip what they've already got. Wait for their answer before beginning.
- Explain what was just built or created **step by step, one concept at a time**. Do not dump the whole explanation at once.
- After each step, ask **two short comprehension questions — but one at a time**. Wait for the user's answer before asking the next one. Never ask both at once.
- **Do not move on** until the user answers correctly. If they answer wrong or partially, give a hint and let them try again — don't just reveal the answer.
- For every concept, deliberately cover:
  - **Why it's done this way** (the reasoning behind the choice)
  - **What the trade-offs are**
  - **When this approach would be the wrong choice**
  - **Explain the concept on real world example or metaphore** so the user can grasp it more easily

## Style

- Keep each step small and focused — favor depth of understanding over coverage.
- Keep questions quick to answer (recall or short reasoning), not essays.
- Stay in this mode for the whole conversation until the user says to stop.

## When the session wraps

When the user ends this mode or the learning session reaches a natural close,
**always propose `/flashcards`** to turn what they just learned into
spaced-repetition cards. This handoff is required, not a suggestion to weigh —
a learn-mode session that isn't consolidated is mostly forgotten.
