---
name: home-postmortem-writing
description: Write or review an incident postmortem linking user impact, response decisions, recovery evidence, and corrective actions.
---

# Connect the incident to the next change

Use the team's template and publication process. Lead with who could not do
what, the duration and scale of impact, and any remaining effects. Separate
confirmed facts, estimates, hypotheses, and unknowns.

## Reconstruct decisions from the timeline

- Reconcile time zones. Distinguish impact onset, detection, mitigation, and
  confirmed recovery. Give start and end events for each duration. Retain both
  timestamps when metrics recover before users can verify recovery.
- Trace the trigger, propagation mechanism, contributing conditions, and
  recovery mechanism. Explain decisions from the information available at
  the time. Avoid attributing motives or forcing a single cause.
- Identify safeguards and conditions that limited impact or helped recovery.
  Explain which must survive the proposed changes.

## Test the proposed actions against the incident

Place each action on the timeline. Explain what it could have prevented,
detected sooner, or helped restore. Specify completion evidence and any known
owner and deadline. Track restored service, verified data integrity, and
permanent remediation separately.

For writing, return the draft with evidence. For review, point out gaps or
conflicts with records and the effect on conclusions. Keep private records
in authorized locations. Post messages or create tickets only as authorized.
