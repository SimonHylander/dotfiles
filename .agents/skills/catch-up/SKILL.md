---
name: catch-up
description: Trigger this if the user says 'catch up' or 'catch me up'.
---

# Catch Up

Get the user back into flow on an old thread with minimal cognitive load, or
clear it out if the work is no longer needed.

A "catch up" request authorizes closing this thread's own PRs and issues,
posting the teammate handoff comment, rebasing with `--force-with-lease`,
cleaning up task-started resources, and settling the thread on DROP. On a
teammate's PR, only comment: never merge or close it. Use
`leaving-pr-comments` for every GitHub comment.

## 1. Decide DROP or CONTINUE

List the thread's own work from its history: PRs, issues, branches, and the
resources it started, each with its recorded handle. In T3 Code,
`list_thread_pull_requests` and `list_thread_issues` return the linked ones.

Fetch latest `origin`, then check each item against live GitHub and the
current default branch:

- Was our PR already merged or closed?
- Does the problem still exist on the default branch, or was it fixed,
  removed, or obsoleted by newer architecture?
- Is it still significant enough to deserve the user's attention?

Choose DROP only when the evidence is clear. Choose CONTINUE when the work is
still needed or the call is borderline. Done when you hold one verdict and the
evidence behind it.

## 2A. DROP: close, notify, clean up, settle

1. **Close:** Close this thread's open PRs and issues, each with a one-line
   comment citing the evidence: the merged fix, the replacing PR, or the
   removed code.
2. **Notify:** If ours closed in favor of a teammate's open PR, comment on
   their PR. Link ours, say it closed in favor of theirs, and ask them to tell
   the user directly if theirs won't merge.
3. **Clean up:** Stop the processes and resources this thread started (dev
   servers, watchers, tunnels, preview processes, temp databases and branches)
   by recorded handle only: task ID, PID after checking its command line, DB or
   branch name. Never match by port, process name, or pattern. Leave shared
   data, items without a handle, and the user's dirty worktree files untouched,
   and list them in the receipt. In T3 Code, call `unwatch_pull_request` on any
   PR you watch.
4. **Settle:** If every close and comment succeeded, call `t3_thread_organize`
   with `settle` as your last tool call when in T3 Code, then post a brief
   receipt. On any failure, report the blocker and leave the thread unsettled.

## 2B. CONTINUE: modernize and ELI5

1. **Modernize:** With a PR, follow the `modernize` skill. Its `CLOSE` verdict
   sends you to DROP. Its `REWORK` verdict stops before pushing, and the
   smallest credible rewrite goes into the ELI5. Write the ELI5 in place of its
   report. With no PR yet, rebase a clean local branch onto the latest base and
   leave dirty edits untouched.
2. **ELI5:** Leave the thread unsettled and summarize in plain English the user
   can scan in 15 seconds:
   - **What this is:** one sentence on the problem and why it still matters.
   - **Where it's at:** PR or issue link, what's built, rebase or rework
     status, and live CI and review state.
   - **What's left:** 1 to 3 bullets on actual blockers or remaining work.
   - **Next step:** one concrete action or single decision, recommendation
     first.
