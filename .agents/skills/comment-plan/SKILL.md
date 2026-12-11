---
name: comment-plan
description: "Run Comment Sicko in a throwaway worktree and plan which comments to delete, encode as code, types or lint rules, or remove by refactoring."
disable-model-invocation: true
---

# Comment plan

Plan the comment prune for a scope. The plan is the only output: the caller's checkout stays as it was.

## Scope

Use the caller's path, files, or diff. Otherwise use the current diff against the base branch, default `main`.

## Classes

- **Delete**: the comment narrates what the code already says, is stale, or is commented-out code. Nothing is lost when it goes.
- **Encode**: the comment states a true rule the code does not enforce. Name the cheapest encoding:
  - _code_: a rename, an extracted function, or a named constant that says it.
  - _type_: a branded type, discriminated union, `readonly`, `satisfies`, or exhaustive switch that makes the wrong use fail to compile.
  - _lint rule_: a rule that fails on the wrong pattern across the repo, ratcheted with the **codebase-gardening** skill.
- **Refactor**: the comment excuses a workaround for a surprise in our own code, such as a Comment Sicko `MUST KILL`. Name the root cause and the reshape that removes the workaround and the comment together.
- **Keep**: an exception on Comment Sicko's keep list, or a `REVIEW` foreign rule nobody has checked.

## Steps

1. Run steps 1 and 2 of [`no-comments`](../no-comments/SKILL.md), and spawn Comment Sicko with `isolation: "worktree"` so its deletions land in the worktree. Stop after step 2. Done when you hold the accepted report and the worktree diff: every deleted comment, `MUST KILL` flag, and `REVIEW` keep.
2. Classify. Give every item in the report exactly one class. Done when no item is unclassified or has two classes.
3. Group. Merge Refactor and Encode items that share one root cause into one entry, because one change removes them all. Done when each entry names one root cause and lists its comments as `file:line`.
4. Remove the worktree and report the plan in this order:
   1. Keep: each comment with the exception or foreign rule it claims.
   2. Delete: the count and the `file:line` list.
   3. Encode entries: each with its encoding (code, type, or lint rule) and the exact symbol.
   4. Refactor entries: each with its root cause, the reshape, and the comments it removes, ordered by comments removed.

   Done when every report item appears in exactly one section.
