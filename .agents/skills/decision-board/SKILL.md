---
name: decision-board
description: Show pending decisions as a visual board of option cards with trade-offs and one recommendation each, instead of prose. Use when handing the user decisions to make, or when they ask to see options, trade-offs or recommendations visually.
---

# Decision board

A **board** is one HTML page: one card per decision, options side by side, each option's trade-offs as `+` and `−` lines, the recommended option outlined. The reader decides from the board without reading paragraphs.

## Steps

1. **List the decisions.** Keep only questions where the user's answer changes what gets built. Chores, build details and settled rulings stay off the board; name them in one line of the reply. Done when every remaining item is a choice between options only the user can make.

2. **Write each card in plain words.** The reader sees only this page, so every term is explained where it appears: no ticket codes, finding codes or internal names unless the same card says what they mean. A card holds:
   - the question, as one line
   - one line of context: what the thing is, with a concrete example
   - 2 or 3 options. Each has a short title, 1 to 3 `+` lines and 1 to 3 `−` lines, each a few words. Every option shows at least one cost, the recommended one included.
   - exactly one option marked recommended
   - optional: one muted note when the choice touches an earlier ruling, saying how they differ

   Done when a reader new to the work can pick an option from the card alone.

3. **Add evidence where a number decides it.** When options produce different figures and one figure is the known truth, draw a bar row per option against that truth: green for the one that matches, red for the ones that miss, a dashed bar for "produces nothing". Put a one-line caption under it for the case where the options agree. Use a table only for a mapping the user confirms row by row.

4. **Build the page** from [`template.html`](template.html): copy it, replace the example cards, keep its CSS. In T3 Code, run `html_preview`, check the screenshot for clipped text or a card that wraps badly, fix, then `html_render` with the previewed height. Elsewhere, write the file to the scratchpad and give its absolute path.

5. **Reply in two or three lines**: what was left off the board and why, and how to answer (for example "reply with the numbers you accept, or name the option you want instead"). The page carries the content, so the reply does not repeat it.
