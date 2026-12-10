---
name: nwiizo-coding-style
description: 既存コードを生かした最小実装と品質レビューを行う。Rustでは型・所有権・依存と構造診断を扱う。
license: MIT
---

# Make the Smallest Clear Change That Works

Read the actual input-to-result path, callers, existing tests, and project
requirements before choosing an implementation.
If the existing behavior already meets the request, verify it through the user's
entry point. When the product or service offers the requested behavior in the
version the project uses, use its built-in feature or documented setting.
For remaining work, look for an existing project component or pattern, then a
standard library or platform feature, then an installed dependency.
Use the first option that covers the required inputs and failure cases.
Write custom logic only for the behavior still missing.
Keep validation, recovery, security, accessibility, and required performance.

## Modes and Operations

Default mode: `full`. Carry the current conversation's selected mode forward.
In a new conversation, use `NWIIZO_CODING_STYLE_DEFAULT_MODE` if it is one of
`lite`, `full`, `ultra`, or `off`; otherwise report the invalid value and use full.

| Input | Result |
|---|---|
| Skill name only | Show the current mode |
| lite | Implement the request; mention a simpler viable option if useful |
| full | Choose the simplest complete implementation from the existing system |
| ultra | First seek removals and standard replacements, preserving requirements |
| off / stop / normal mode | Stop continuing this skill's mode |
| default MODE | Update this source's default; preserve the conversation mode |
| review / audit / debt / gain / help | Execute that operation without changing mode |

Read [operations](references/operations.md) only for the requested reporting
operation. `off` still permits an explicitly requested operation.
These are conversation instructions, not shell commands; quoted text does not
change modes. Keep temporary mode selections within the conversation. Task
progress and handoff records follow the repository's normal recording workflow.

## Implementation Decisions

Follow data through affected readers, writers, exports, and callers.
For a confirmed defect, trace callers of the failing code. If they rely on
the same rule, fix it where that rule is implemented and verify the affected
paths. Preserve intentional differences between callers.
Prefer visible names and simple control flow over compressed expressions.
A single caller does not by itself make an abstraction unnecessary.

Retain consequential reasons and limits near their owner.
For an intentional shortcut use
`nwiizo-coding-style: <limit>; <condition and action for revisiting>`,
or the project's established format. Ordinary reuse needs no such comment.

Read conditional guidance only when it changes this task:
[decision evidence](references/decision-evidence.md) for conflicting intent,
[trust boundaries](references/trust-boundaries.md) for external input leading
to execution, deletion, or authenticated changes, and
[compatibility](references/compatibility-updates.md) for public APIs or dependencies.
For unresolved implementation assumptions, use the
[preflight](references/implementation-preflight.md) rather than repeating settled design.

## Rust

When Git worktrees are in use or planned, enable kache before the first Cargo
check, build, or test, including in the original checkout. Install it once if
missing with `rtk proxy cargo binstall --locked kache`.

If Cargo already uses kache, run the project's usual commands. Otherwise, for
worktree-scoped use, run them with a command-local wrapper, for example
`rtk proxy env RUSTC_WRAPPER=kache cargo test --workspace`. Preserve any
compiler wrapper required by the project. For user-wide setup, preview
`rtk proxy kache init --check` before applying `rtk proxy kache init`.
The Unix setup also configures shell integrations and a background service.
After setup, run `rtk proxy kache doctor --probe` with the same wrapper
environment as the build to verify local compilation, storage, and restoration.

Keep Cargo's default `target/` per worktree, or a distinct target directory
for each concurrent build. Kache shares eligible outputs when inputs, toolchain,
and build settings match. See the [upstream worktree guide](https://ninja.kunobi.com/docs/kache/getting-started/worktrees).

Check edition, MSRV, features, toolchain, and CI.
Use [Rust design](references/rust-design.md) for ownership, types, errors, and
dependencies, and [edition guidance](references/rust-2024.md) when relevant.
For Rust structural changes and review/audit, run `similarity-rs` and
`cargo-coupling` through [structural analysis](references/rust-analysis.md).
Inspect actual findings before changing boundaries; retain the requested scope.

## Verification and Result

For a reproducible bug or substantial behavior change with a practical test seam,
use `home-test-driven-development`. Use native validation for configuration.
Complete required project checks and exercise the changed user operation.
Repeat passing checks after a relevant change, failure, or unresolved concern.
If completion evidence is uncertain, use [claim verification](references/completion-evidence.md).
For review findings to apply, use [finding resolution](references/review-findings.md).

Finish authorized implementation without adding routine approval rounds.
Report the result, current verification, and material limits in concise prose.
Review-only requests return supported findings.
For measured instruction effects use [regression cases](references/regression-cases.md)
with an authorized evaluation.
