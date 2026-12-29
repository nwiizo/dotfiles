---
name: nwiizo-coding-style
description: Implement features, fix bugs, and simplify code using existing capabilities. Verify user-visible behavior, review diffs, audit repositories, diagnose Rust structure, or manage the conversation's coding mode.
license: MIT
---

# Scope the change around a user operation

For a bare invocation, mode change, review, or audit, start with
[modes and operations](#modes-and-operations).

Trace a concrete input through the user's entry point to success and failure.
If the installed version already supports the request, verify and show how.
Otherwise check built-in features, project components, the standard library,
platform facilities, and installed dependencies. Implement what remains.

## Choose the relevant workflow

| Task | Establish first | Verify afterward |
|---|---|---|
| Feature | A concrete input and result. Check [reader and writer compatibility](../home-data-shape-contract/SKILL.md) for stored or public values | Read the result back through the entry point and try the existing default |
| Bug fix | [Reproduce and isolate](../home-systematic-debugging/SKILL.md) an unknown cause. Find other paths using the same rule | Fix the rule at its source. Check the original failure and other callers |
| Simplification or replacement | Accepted and rejected values, errors, ordering, and effects | Compare the same inputs. Inspect config and persisted references before removing the old path |
| Performance | [Workload and baseline](../home-systematic-debugging/performance-experiments.md) | Confirm equivalent work completed before comparing results |

For a reproducible bug or significant behavior change with a practical test seam,
[demonstrate failure before the fix](../home-test-driven-development/SKILL.md).
Validate configuration natively and exercise lazy-loaded features. For installs,
check the executable resolved on PATH. Keep login codes and credentials in the
user's terminal. Distinguish simulated checks, authenticated identity, and a
real service response.

## Make the implementation easy to follow

Choose names and control flow that reveal where values come from and what can
change them. Remove unnecessary forwarding layers and synchronized derived
state. When an internal API can migrate as a unit, move callers and tests, then
remove the old path. Even a single caller may need a boundary for testing
failures or separating permissions.

Preserve validation, recovery, security, accessibility, and required performance.
Document intentional limits near their owner using the project format or
`nwiizo-coding-style: <limit>; <condition and action for revisiting>`.

- For conflicting requirements and implementation, check [decision evidence](references/decision-evidence.md).
- For external input reaching execution, deletion, or authenticated changes, trace [trust boundaries](references/trust-boundaries.md).
- For public API or dependency updates, check [consumer compatibility](references/compatibility-updates.md).
- When asked to apply feedback, verify [which findings need changes](references/review-findings.md).

Inspect the diff and which required checks actually ran. Report verified behavior
and how failed or missing checks affect the conclusion. Review-only requests
end with findings. For an evaluation of this skill, use the
[regression cases](references/regression-cases.md).

## Rust

For implementation, refactoring, review, and audit, read relevant links from
`~/ghq/github.com/nwiizo/rust-harness/.agents/README.md` or its repository's
top-level `README.md` if the index is missing. Follow the target project's
conventions and checks and the guidance below even if that checkout is unavailable.

- If worktrees are in use or likely, [enable kache](references/rust-worktrees.md)
  before the first Cargo check, build, or test, including in the original checkout.
- Check edition, MSRV, features, toolchain, and CI. Use [Rust design](references/rust-design.md)
  for ownership, types, errors, and dependencies, and [Rust 2024](references/rust-2024.md)
  when relevant.
- For structural changes, reviews, and audits, run both `similarity-rs` and
  `cargo-coupling` per [structural analysis](references/rust-analysis.md).
  Read the affected code before changing boundaries.

## Modes and operations

Default mode: `full`

In a new conversation, honor `NWIIZO_CODING_STYLE_DEFAULT_MODE` when set to
`lite`, `full`, `ultra`, or `off`. Report invalid values and use the default.
Carry the selected mode forward until the user explicitly changes it.

| Input | Action |
|---|---|
| Skill name only | Show the current mode |
| lite | Implement and mention a simpler viable option if useful |
| full | Choose the simplest complete implementation the existing system supports |
| ultra | Look first for removals or standard replacements that meet the requirements |
| off / stop / normal mode | Stop applying the mode |
| default MODE | Update only this file's default, preserving the conversation mode |
| review / audit / debt / gain / help | Run the [requested operation](references/operations.md) even when off, preserving the mode |
