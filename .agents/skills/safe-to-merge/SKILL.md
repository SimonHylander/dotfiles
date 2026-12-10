---
name: safe-to-merge
description: Decide whether a reviewed PR or stack is safe to merge, from the proof that already exists. Use when asked if a change is safe to merge, could break production, or has enough proof.
---

# Safe to merge

Answer one question: would merging this hurt production? Read the **proof** that exists, and **ask** for the smallest piece that is missing. The author makes new proof; you judge it.

**Budget: 15 minutes, read-only.** When it runs out, give the verdict you have and list what you did not open.

## 1. Pin what merges

Write down the head sha, the checks on that head, who other than the author approved it, and how it lands: all at once, or layer by layer with a deploy each.

These become conditions of the verdict, whatever the later steps say:

- a check still running, or red because of the code. Read the failing line to tell a code failure from a stale test.
- a head behind its base. CI ran it merged with an older base at best, so a rebase and green checks come first.
- no approval from anyone but the author.

## 2. Name what could hurt

Read the source diff before the description, the comments or any earlier summary. Give this step to a fresh subagent, with the diff and this section alone, when you wrote the change or have followed its story. Above about 1,000 changed source lines, use one subagent per part in parallel, and make code that other features run through its own part.

List the **failures**, worst first, each as: trigger, what the user sees, `file:line`. Look in four places:

- **What the diff removes.** Go through every deleted file and block: a cache, a guard, a filter, a limit, a log field, a fallback. Say what each did for production and what does it now.
- **What else runs through it.** For each caller, what the user sees and what the log says when the call times out, is refused, is cut off halfway, or comes back empty.
- **What it writes** outside the process: records, messages, published packages, other teams' systems.
- **Whether it runs at all.** Follow the reported case from its entry point to the changed line. A fix that is never reached is a failure too.

Done when every deletion is accounted for, and every changed source file is behind a failure or cleared in a few words. Report the five worst in total and count the rest. Confirm each "could happen" against real data or the code before it enters the list.

When only tests change, the one failure to look for is a weakened assertion. Without one, go to the verdict.

## 3. Match each failure to its proof

For each failure, find the artefact that would look different if the failure were real, and open it. Grade it:

- **Seen**: the changed code ran on this failure's trigger against the real system, and the result was compared with the old behaviour or the source of truth.
- **Tested**: a named test goes red for this failure, and it passed on this head.
- **Claimed**: someone says so, or the artefact is from another version, stubs out the part at risk, or never contains the trigger.
- **None**.
- **Real**: you can show that the failure happens.

A number or a "matches X" from a description is Claimed until you open its source.

## 4. Weigh it against the way back

Find how the change is turned off (a flag, a per-customer switch, a rollback or a revert), what that cannot undo, and which signal would show the failure.

A failure shows up when a user or a log would tell you about it.

| | Shows up soon and can be undone | Silent, or cannot be undone |
|---|---|---|
| **Seen** or **Tested** | Merge | Merge |
| **Claimed** or **None** | Merge and watch: name the signal and who looks | **Ask** |
| **Real** | The user accepts it, or it is fixed first | Fix first |

A trade-off made on purpose, such as slower but fresher answers, is Real: give the user its size and who notices.

## 5. Ask

Write one ask for each blocking failure: the cheapest observation that would settle it, the result that means safe, who can make it, and how long it takes. Prefer, in order: opening something that exists, a log or data query, a screenshot, one before-and-after run of the real case, a new test.

Make the observation yourself when it is one read-only action and the budget allows it. Anything that needs a harness, a write or someone's environment stays an ask.

## Report

1. The failures, one row each: trigger, proof and grade with a link, what to do. Write "none" when there are none.
2. The asks and the questions for the user, cheapest first.
3. What you did not open.
4. Last line, the verdict: **Merge**, **Merge after** the named conditions and asks, or **Don't merge** with the failure that decides it. Add your confidence and the one thing that would change it.
