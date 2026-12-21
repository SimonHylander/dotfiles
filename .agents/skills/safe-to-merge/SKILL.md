---
name: safe-to-merge
description: Evaluate the state of a PR - what could go wrong, what proof covers it, and whether it is safe to merge. Use when asked if a change is safe to merge, could break something, or has enough proof.
---

# Safe to merge

Answer one question: would merging this cause harm? Read the **proof** that exists, and **ask** for the smallest piece that is missing. The author makes new proof; you judge it.

**Budget: 15 minutes, changing nothing outside a scratch folder.** When it runs out, give the verdict you have and list what you did not open.

## 1. Pin the state

Record the head commit, whether it contains its base's latest commit, the latest run of each check on that head, and each approval from a person other than the author. Leave the description unread until step 2 is done.

Whatever is not current, green and approved becomes a condition of the verdict. For a failing check, read the failing line and say whether the change or the check is wrong.

## 2. Name the risks

Read the diff before any description, comment or summary. Give this step to a fresh subagent, with the diff and this section alone, when you wrote the change or have followed its story. Split a diff too large to read within the budget across parallel subagents.

For each risk, record the trigger, who it harms, how and where (`file:line`).

- **Removed:** what did each deleted line do (a guard, a cache, a limit, a filter, a fallback, a log field), and what does that now?
- **Reached:** what else depends on the changed code, and what does each caller do and log when it fails, times out or returns nothing?
- **Written:** what survives a revert? Trace the head's first read and write of a record saved by the base, with any new fields absent. Include unsent edits and retries after a failed write or a lost response.
- **Run:** does the case this change is for reach the changed code?

Finish when every deletion is accounted for and every changed file has a risk or a brief reason to clear it. For a diff that ships nothing, look for weakened checks.

## 3. Match each risk to its proof

After the independent diff review, collect prior findings from the conversation and every PR in the stack. Keep their IDs. Mark each **fixed** with evidence on this head, **accepted** if the user explicitly accepted the risk, or **open** otherwise. For partial fixes, name what remains open.

Use the verification the project maintains for itself, usually as a project-local skill:

- **Verification** drives the real product the way a user does. It counts for a risk when its evidence shows the affected behaviour on this head.
- **Formal verification** checks a property over every case in a stated scope. It counts when the property is this risk, and the code it covers is unchanged since the commit it was last confirmed against.

When either covers changed code but has no run on this head, it is stale, and its own command is the first ask.

Before ranking risks, compare the same trigger and starting state on the base and head. Use existing results or run the case on both. For a stack, compare the tip with the base of the first PR.

- **New** means the change introduces the harm. Count new reliance on an existing limit as new, such as a guard that treats a capped list as complete.
- **Worse** means the harm happens more often, reaches more users, costs more or is harder to detect or undo.
- **Already present** means the base causes the same harm at least as often and as severely. Track it separately from merge blockers.

If you cannot compare the builds, mark the comparison **unknown** and state what evidence is missing.

Then, for each risk, open the artefact that would look different if the risk were real. Grade it:

- **Proven**: formal verification that counts rules the risk out. State its scope.
- **Seen**: the changed code ran on this risk's trigger against the real system, and the result was compared with the old behaviour or the source of truth.
- **Tested**: a named test goes red for this risk, and it ran and passed on this head.
- **Claimed**: someone says so, or the artefact is from a version whose code at risk differs, replaces the part at risk with a stand-in, or never contains the trigger.
- **None**.
- **Real**: you can show that it happens.

A statement in a description is Claimed until you open its source.

## 4. Weigh it against the way back

Find how the change is undone (a flag, a rollback, a revert), what undoing does not restore, and what would reveal the risk.

| | Revealed soon, and undone | Silent, or not undone |
|---|---|---|
| **Proven**, **Seen** or **Tested** | Merge | Merge |
| **Claimed** or **None** | Merge and watch: name the signal and who looks | **Ask** |
| **Real** | The user accepts it, or it is fixed first | Fix first |

A cost the change takes on purpose is Real: give the user its size and who notices.

## 5. Ask

Write one ask for each blocking risk: the cheapest observation that would settle it, the result that means safe, who can make it, and how long it takes. Prefer something that exists over a rerun of existing verification, a rerun over a new observation, and a new observation over a new test.

Make the observation yourself when it is one action within the budget.

## Report

1. The state from step 1.
2. Give the five worst risks one row each with the trigger, base comparison, linked proof, grade and action. Count the rest. Include every prior finding by ID and status from step 3, even beyond five. Write "none" if both lists are empty.
3. Verification: what covers this change, the commit it last ran on, what is stale, and the risks nothing covers. When a silent or irreversible risk has no cover, suggest `/create-verification-skill` or `/create-formal-verification-skill` as follow-up.
4. The asks and the questions for the user, cheapest first.
5. What you did not open.
6. Last line, the verdict: **Merge**, **Merge after** the named conditions and asks, or **Don't merge** with the risk that decides it. Add your confidence and the one thing that would change it.
