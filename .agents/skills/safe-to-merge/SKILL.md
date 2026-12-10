---
name: safe-to-merge
description: Decide whether a reviewed PR or stack is safe to merge, from the proof that already exists. Use when asked if a change is safe to merge, could break production, or has enough proof.
---

# Safe to merge

Answer one question: would merging this hurt production? Read the **proof** that exists, and **ask** for the smallest piece that is missing. The author makes new proof; you judge it.

**Budget: 15 minutes, changing nothing outside a scratch folder.** When it runs out, give the verdict you have and list what you did not open.

## 1. Pin what merges

Write down the head sha, the checks on that head, who other than the author approved it, and how it lands: all at once, or layer by layer with a deploy each. Leave the description unread until step 2 is done.

These become conditions of the verdict, whatever the later steps say:

- a check still running, or red because of the code. Read the failing line to tell a code failure from a stale test.
- a head behind its base. CI ran it merged with an older base at best, so a rebase and green checks come first.
- no approval from anyone but the author.

## 2. Name what could hurt

Read the source diff before any description, comment or summary. Give this step to a fresh subagent, with the diff and this section alone, when you wrote the change or have followed its story. Above about 1,000 changed source lines, use one subagent per part in parallel, and make code that other features run through its own part.

List the **failures**, worst first, each as: trigger, what the user sees, `file:line`. Look in four places:

- **What the diff removes.** Go through every deleted file and block: a cache, a guard, a filter, a limit, a log field, a fallback. Say what each did for production and what does it now.
- **What else runs through it.** For each caller, what the user sees and what the log says when the call times out, is refused, is cut off halfway, or comes back empty.
- **What it writes** outside the process: records, messages, published packages, other teams' systems.
- **Whether it runs at all.** Follow the reported case from its entry point to the changed line. A fix that is never reached is a failure too.

Done when every deletion is accounted for, and every changed source file is behind a failure or cleared in a few words. Keep failures you can point to in the code, report the five worst in total and count the rest. A failure that production already has belongs to another change: mention it and move on.

When only tests change, the one failure to look for is a weakened assertion. Without one, go to the verdict.

## 3. Match each failure to its proof

Start with the project's own verification skills, in `.agents/skills`, `.claude/skills` and `.cursor/skills`. Their names vary, so go by what they do:

- One that **drives the real app** lists the features it covers and what proves each. It counts for a failure when its evidence shows that feature, driven on this head.
- One that **verifies formally** (a model, a proof, generated inputs) lists the files and functions it covers and the commit it was last synced to. It counts when its property is this failure, and the covered code is unchanged between the sync commit and this head. If the code changed, the pass is about the old code.

When a skill covers a changed file but has no run on this head, its own command is the first ask.

Then, for each failure, find the artefact that would look different if the failure were real, and open it. Grade it:

- **Proven**: a formal check in sync with this head rules the failure out. Write down its bounds, because a trigger outside them is not covered.
- **Seen**: the changed code ran on this failure's trigger against the real system, and the result was compared with the old behaviour or the source of truth.
- **Tested**: a named test goes red for this failure, and it passed on this head.
- **Claimed**: someone says so, or the artefact is from another version, stubs out the part at risk, never contains the trigger, or is a formal pass out of sync with this head.
- **None**.
- **Real**: you can show that the failure happens.

Tests rarely reach a failure that needs a certain order of events (a race, a retry, a crash halfway) or one input among all. Grade it **Tested** only when the test produces that order or input.

A number or a "matches X" from a description is Claimed until you open its source.

## 4. Weigh it against the way back

Find how the change is turned off (a flag, a per-customer switch, a rollback or a revert), what that cannot undo, and which signal would show the failure.

A failure shows up when a user or a log would tell you about it.

| | Shows up soon and can be undone | Silent, or cannot be undone |
|---|---|---|
| **Proven**, **Seen** or **Tested** | Merge | Merge |
| **Claimed** or **None** | Merge and watch: name the signal and who looks | **Ask** |
| **Real** | The user accepts it, or it is fixed first | Fix first |

A trade-off made on purpose, such as slower but fresher answers, is Real: give the user its size and who notices.

## 5. Ask

Write one ask for each blocking failure: the cheapest observation that would settle it, the result that means safe, who can make it, and how long it takes. Prefer, in order: opening something that exists, the command of a verification skill, a log or data query, a screenshot, one before-and-after run of the real case, a new test.

Make the observation yourself when it is one action within the budget. Anything that needs a harness, a write or someone's environment stays an ask.

## Report

1. The failures, one row each: trigger, proof and grade with a link, what to do. Write "none" when there are none.
2. Verification: which skill or formal check covers this change, the commit it last ran on, and the failures nothing covers. When a silent or irreversible failure has no such cover, suggest `/create-verification-skill` for app behaviour or `/create-formal-verification-skill` for ordering and every-input failures, as follow-up work.
3. The asks and the questions for the user, cheapest first.
4. What you did not open.
5. Last line, the verdict: **Merge**, **Merge after** the named conditions and asks, or **Don't merge** with the failure that decides it. Add your confidence and the one thing that would change it.
