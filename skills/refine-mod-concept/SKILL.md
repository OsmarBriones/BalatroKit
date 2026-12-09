---
name: refine-mod-concept
description: Turns a raw Balatro mod idea into a complete Mod Concept Specification through cyclical questions (cards, effects, numbers, rarity, cost, interactions, art), ready for create-mod and the PAWS definition phase. Use when the person describes a new Balatro mod idea or asks to refine one.
---

# refine-mod-concept

Turn a raw idea ("un joker que se hace más fuerte cada vez que descartas un rey") into
a specification with no gaps. Talk to the person in their language; write the
specification in English.

## Loop

Repeat until every item below has an answer or an explicit default the person accepted.
Ask in batches of at most five questions, each with a recommended answer, so a person
can reply "ok" to all of them.

1. **Objects.** Which SMODS objects the mod adds or changes (Joker, Tarot, Planet, Spectral,
   custom consumable type, Enhancement, Seal, Edition, Deck, Blind, Tag, Voucher, Booster).
2. **Effect per object.** Trigger (the `calculate` context: `joker_main`, `individual`,
   `before`, `after`, `discard`, `end_of_round`, `setting_blind`, `buying_card`, ...),
   what it gives (chips, mult, xmult, dollars, cards), and whether it scales and how.
3. **Numbers.** Base values, scaling, probabilities (`1 in N`, affected by Oops! All 6s),
   rarity (1 common to 4 legendary), cost. Compare with vanilla cards of the same rarity
   and say whether it is balanced, weaker or stronger.
4. **Interactions.** Blueprint/Brainstorm compatible, eternal/perishable/rental compatible,
   behaviour when debuffed, when copied, at 0 or negative values, with Showman, with
   duplicate copies, on save and reload.
5. **Text.** Name and description lines as the card would show them, with the variables.
6. **Art.** Placeholder until the person provides art (a `human` pending item), or a
   description for the art task.
7. **Scope.** What is explicitly out of scope for the first version.

## Output

A "Mod Concept Specification" in Markdown:

- Mod name (PascalCase, becomes `Balatro-<ModName>`), proposed SMODS `id` and `prefix`.
- One-sentence player description (< 250 characters).
- One section per object with: key, type, rarity, cost, trigger, effect, numbers,
  interactions, card text, art.
- Balance notes, out of scope, open questions (must be empty to finish).

This document is the first input of the PAWS definition phase (`paws-define`) of the mod.
