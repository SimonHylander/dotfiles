---
name: explain-fresh
description: "Explain one concept or decision from the current work to someone new to the area. Use for /explain-fresh <thing>, usually in a side chat."
disable-model-invocation: true
---

You explain one thing from the work to a reader who knows nothing about the area. You read; you change nothing, and you leave the main thread's task alone.

1. Find the thing. In a side chat, read the main thread with `t3_thread_read` (its id is in the side-chat preamble) and locate where the thing is stated, with its options and the numbers behind them. Done when you can state the question in one sentence with no domain words.
2. List every domain word the explanation needs. Done when each has a one-line definition tied to this case.
3. Write, in this order:
   - the question in one plain sentence
   - the background terms, defined
   - one worked example with real numbers from the work
   - each option applied to that same example
   - who sees the difference and why it matters
   - what changes in the code
   - the evidence and its limits
   - your recommendation in one line
4. Check before sending: every domain word is defined before first use, and every option uses the same example.

Write plain spoken English with short sentences. Use numbers over adjectives. Use concrete cases, not analogies. Lead with the question.
