---
name: taste
description: Review code or a system against Simon's engineering taste, verify fixes to taste findings, or add a preference.
---

# Taste

[TASTE.md](TASTE.md) holds Simon's preferences as numbered entries (`T1`, `T2`, ...). Read it in full before any step.

If the argument starts with `add`, follow [Add an entry](#add-an-entry). When asked to fix findings, including in a follow-up, use [Verify fixes](#verify-fixes). Otherwise review.

## Review

1. **Establish the baseline.** Use the named diff, path, PR or system. With no argument, review the current branch since it diverged from the default branch. Identify the files or components in scope and the observable behavior the change must preserve.
2. **Apply every entry.** Run each entry's check against every unit in scope. Done when every entry has a verdict: `pass`, `finding` with `file:line`, or `n/a` with the reason.
3. **Climb every finding.** For each finding, name the highest tier of the trust hierarchy that could catch it next time: a type, a lint rule, or a test. Done when every finding has a climb, or a reason it can only live in review.
4. **Report.** List findings as `F1`, `F2`, ... ranked by severity. Each states the entry it breaks, the location, the evidence, the proposed fix and the climb. Distinguish observed failures from unverified risks. For each fix that could change behavior, name what it could break and how to check it. Close with one line per entry giving its verdict.

## Verify fixes

1. **Challenge the proposed fix.** Confirm the finding against the current code. For fixes that affect other callers or external writes, follow [blast radius](../blast-radius/SKILL.md) to check the assumption that makes the fix safe.
2. **Verify the outcome.** Before editing, record the baseline using the focused checks from T3. Apply the smallest fix and repeat those checks. Only the intended behavior should change. A refactor should preserve all observable results.
3. **Review the fixes together.** Review the diff from the pre-fix baseline to the final implementation for side effects the original findings missed. Recheck affected claims under T8. Close a finding only when the evidence supports it. For each open finding, state what remains unverified.

## Add an entry

1. Find the entry closest to the new preference. If one covers it, sharpen that entry instead of adding a second.
2. Otherwise append the next `T` number. Write the target as a positive statement and give it a check the reviewer can run against a diff.

Done when the preference lives in exactly one entry and that entry has a check.
