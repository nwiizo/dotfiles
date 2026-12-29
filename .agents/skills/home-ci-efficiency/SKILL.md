---
name: home-ci-efficiency
description: Improve CI wait time, total runner usage, or failure rate while preserving detection. Use home-systematic-debugging for a single failing test or build.
---

# Identify the time CI should save

Distinguish earlier failure feedback, earlier delivery, and lower cost.
Use run history to find which jobs actually held up review or deployment.
See [CI parallelism](../empirical-research/references/ci-parallelism.md)
when these goals favor different choices.

## Establish the baseline

Read workflows and called scripts. Compare dependencies, permissions, and
execution conditions with actual runs. Separate queue time, setup, build,
tests, and artifact transfer. Measure the critical path and total runner time.
Distinguish first-attempt failures, retries, and missing results. Check the
billing terms before estimating cost.

| Candidate | What could offset the benefit? |
|---|---|
| Parallel jobs | Repeated setup, fixture contention, longer runner queues for other runs |
| Caching | Restore and save costs, cache misses, artifacts from untrusted writers |
| Rust build changes | Different profiles, features, or targets. Prefer existing `cargo build --timings` output and preserve active build artifacts |
| Moving or combining checks | Lost triggers or matrix entries, new skip paths, weaker assertions or thresholds, lint exceptions, altered release cancellation |

## Verify detection

Map each required check to behavior, command, and execution conditions.
Exercise success, a known failure, and cache misses where relevant. Compare
multiple runs with equivalent inputs and cache states. Report elapsed time,
total runner time, and failure behavior separately. If execution is unavailable,
label static findings and predicted effects.
