---
name: lesson
description: Turn a mistake or correction into a reusable rule with a verification step, correct/incorrect examples and a short CLAUDE.md form, then ask where to save it. Use when the user invokes /lesson.
disable-model-invocation: true
---

# Lesson

Extract a reusable rule from a mistake or correction.

## When to use

Invoke with `/lesson` after a mistake has been identified or a correction given.

## Instructions

1. **Name the pattern** — identify the root cause, not just the symptom.
2. **Produce the following output:**

### Rule
One sentence that prevents this mistake. Written as a direct instruction (e.g., "Always X" or "Never Y").

### Verification step
A concrete check the agent should run before finishing any related task (e.g., "grep for X", "run Y command", "confirm Z in output").

### Examples
- **Correct:** a short code snippet or action showing the right approach
- **Incorrect:** the same scenario showing the mistake

### Short form
The shortest possible wording for embedding in CLAUDE.md (under 15 words).

3. **Ask where to save it:**
   - **Feedback memory** — project-scoped, good for first-time lessons
   - **CLAUDE.md rule** — global, for patterns that recur across projects
   - **Rule file** (`.claude/rules/<topic>.md`) — for topic-specific or path-specific guidance

4. Save to the chosen location after user confirms. When saving to CLAUDE.md, use the **Short form**. When saving as a memory or rule file, include the full output.
