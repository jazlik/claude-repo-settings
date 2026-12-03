---
name: flashcards
description: Generate Q/A flashcards from the current conversation for spaced-repetition review. Focuses on key concepts, decisions, and error signals over syntax details; answers are 2-3 sentences and questions test application, not just definitions. Outputs an Anki-ready block. Use when the user invokes /flashcards or asks to turn a conversation into flashcards / study cards.
disable-model-invocation: true
---

# Flashcards

Turn the current conversation into Q/A flashcards the user can drop into a
spaced-repetition system.

## What to generate

- First generate the topics on **what we actually discussed** in this conversation.
- Present these topics to the user in a form of a list with short description and ask which topic we should focus on.
- Base the cards on **what topic the user picked**.
- Focus on **key concepts, decisions, and error signals** — not syntax details
  or trivia that's easy to look up.
- Prefer questions that **test application of knowledge** ("when would X be the
  wrong choice?", "what breaks if…?", "why did we pick Y over Z?", "why it works like this?") over pure
  definition recall.
- Keep each **answer to 2-3 sentences maximum**.
- Aim for a focused set (roughly 5-15 cards) — quality over quantity.
- **Be concrete, not categorical.** Don't restate the concept's own labels back as
  the explanation (e.g. "X handles the fast part, Y handles the safe part" is
  not an answer). Name the actual mechanism, algorithm, or step, and **who/what
  performs each part** — which side does what, and in what order. If a card's
  answer could apply to multiple different real mechanisms without changing a
  word, it's too vague — make it specific enough that it couldn't.

## Output format

1. First, a readable Markdown table with `Question` and `Answer` columns so the
   user can review the cards.
2. Then, an **Anki-ready block** in a fenced code block: one card per line,
   `Question<TAB>Answer`, no header row. Anki imports this directly (File →
   Import, field separator = Tab).

## Always end with this reminder

> ⚠️ These cards only help if you actually review them. Add them to **Anki**
> (or your spaced-repetition tool of choice) now — paste the tab-separated
> block via File → Import. Otherwise they'll be forgotten like the rest of the
> conversation.
