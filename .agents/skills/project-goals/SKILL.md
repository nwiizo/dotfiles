---
name: project-goals
description: Define success criteria and measurements for a project and its subsystems. Assess progress and whether local improvements reached users.
---

# Define success at the point where users can observe it

Use the request, README, examples, and acceptance criteria to identify who
must achieve what, under which conditions. Without a specified target, trace
the main user journey in the current project and name the scope. Distinguish
agreed goals, measured baselines, and proposed targets.

## Follow one case through the system

1. Identify when the need arose and when the user could confirm the result.
   Separate delivery from later impact. Include business and operational
   constraints on sustaining the outcome.
2. For each subsystem, name its direct users, owner, responsibility, output,
   and contribution to the overall goal. For a shared platform, consider
   whether teams can recover without help from the platform owner.
3. Trace waits, returns, duplication, and lost work across handoffs. Find a
   case where every component succeeds but the user fails. Add a check that
   detects that failure from the user's side.

## Challenge the metric

Splitting changes can raise deployment frequency while users wait just as
long for fixes. Decide who acts on each metric and how. Pair it with another
measure when a misleading improvement could change that decision.

| Decision | Specify |
|---|---|
| Measurement | Data source or reproduction, population, period, unit, aggregation, numerator, denominator, exclusions, and retries as applicable |
| Success | Input and expected result, or baseline, justified target, and decision time. If the baseline is missing, specify how to collect it |
| Constraints | Outcomes that must hold during improvement, such as change failure rate alongside speed, and how to detect regressions |

For durations, define start and end events. Separate work, waiting, overlapping
intervals, and unfinished backlog. Use comparable aggregation methods and give
counts and distributions when variation matters. Separate typical variation
from acceptable limits. Identify missing user requirements before setting targets.

## Assess progress

Lead with the overall judgment and give the supporting measurements for each
part. Distinguish missing data, an empty population, and a missed target.
If only one stage improved, locate any displaced waits or costs. For timing
comparisons see [CI parallelism](../empirical-research/references/ci-parallelism.md).

For a shared skill, check discovery in both clients to assess availability.
To assess decision quality, [compare outputs for the same requests](../empirical-research/references/prompt-evaluation/evaluation.md).
