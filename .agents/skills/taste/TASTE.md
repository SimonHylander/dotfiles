# Taste

Simon's engineering preferences, one entry per preference. Each entry states the target and the check that proves a change meets it.

## Trust hierarchy

Codebase > Static analysis > Verification > Prose > Human review.

A rule held higher up is enforced on every change. A rule held in prose or review depends on someone remembering it. Push every rule as high as it can go: that move is a _climb_.

## Entries

### T1 Paved paths

Each problem the change solves uses the codebase's paved path for that problem.

- **Check.** For every new pattern, find the prior art. Flag a second implementation when the existing one fits. When a new caller or input reaches existing code, trace its assumptions about inputs, failure handling and side effects. Verify that those assumptions hold for the new case.
- **Depth:** [codebase-gardening](../codebase-gardening/SKILL.md).

### T2 Anti-patterns

The change follows every anti-pattern the codebase lists in lint config, `AGENTS.md`, or docs.

- **Check:** read the listed anti-patterns before reading the diff, then match each against the diff.

### T3 Test signal

Every test has signal: a plausible regression turns it _red_, and neither the type checker nor another test catches that regression.

- **Check.** For each added or changed test, name the regression that turns it red. Flag tests that catch no distinct regression.
- **Check for gaps.** For each affected behavior, identify what should change and what must stay the same. Find the smallest set of checks that proves both. If a plausible regression would pass the type checker and existing tests, report the missing coverage and the assertion that would catch it.
- **Depth:** [prune-tests rubric](../prune-tests/rubric.md).

### T4 Code over prose

Names, types, and structure carry the meaning. Comments explain only what code cannot express.

- **Check:** for each added comment or doc line, try a rename, a type, or an extraction that says the same thing. If one works, the refactor is the finding.

### T5 Types hold invariants

Illegal states are unrepresentable. External data is parsed at the boundary. Types are inferred from one source.

- **Check:** look for `any`, casts, optional fields that encode a state machine, and hand-written types that copy a schema.
- **Depth:** [type-system-discipline](../principle-type-system-discipline/SKILL.md).

### T6 Sharp boundaries

Domain logic sits in a core with no IO or framework imports. Adapters sit at the edge. Dependencies point inward. Names match the domain language.

- **Check:** trace each new import. A domain module that imports infrastructure is a finding.
- **Depth:** [boundary-discipline](../principle-boundary-discipline/SKILL.md), [model-the-domain](../principle-model-the-domain/SKILL.md).

### T7 Smallest change

The change is the smallest one that solves the stated problem. It carries no abstraction for a requirement that does not exist yet.

- **Check:** for each new abstraction, name the second caller that uses it today.
- **Depth:** [subtract-before-you-add](../principle-subtract-before-you-add/SKILL.md).

### T8 Proven claims

Every claim a PR makes ships with proof that the change does what it says. A visible change ships with a screenshot or video of the result, since visual proof builds the most confidence to merge.

- **Check.** Match each PR claim to a test that fails without the change, command output, a log or visual evidence. Flag unsupported claims and visible changes without a screenshot or video.
- **Check that the proof still applies.** Identify the revision the evidence covers. If later edits affect the behavior it exercised, repeat the affected checks on the final revision. When a result depends on how an external system behaves, verify that assumption against a recorded exchange or a live observation of the same case. Flag any gap.

### T9 Shape names

Every hand-written fixture, constant, test, and comment is named after the shape under test, even when a live probe supplied the shape.

- **Check:** scan added fixtures, constants, test names, and comments for a real customer, person, id, or code. Each one is a finding, fixed with the shape name or a placeholder.
- **Depth:** [name-the-shape](../principle-name-the-shape/SKILL.md).
