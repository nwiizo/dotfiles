---
name: home-incident-runbook-templates
description: Write or revise service-specific on-call runbooks with decision points for diagnosis, mitigation, recovery verification, and escalation.
---

# Give the on-call engineer a next action

Prioritize restoration during an active incident. A documentation request alone
does not authorize production recovery. Derive the service, environment,
permissions, commands, contacts, and thresholds from configuration and
operations records. Distinguish unknowns from proposed choices.

## Order the steps by decision

1. **Trigger.** Describe the user symptom, how to identify the environment,
   and read-only checks for the extent of impact.
2. **Diagnosis.** Give each action's precondition, exact target and command,
   expected observation, and next step for unexpected results. Treat query
   failures and denied access as gaps in evidence.
3. **Mitigation and recovery.** Separate state changes from diagnostics.
   Before destructive actions, identify required authority, target selection,
   impact, stop conditions, and the recovery path. Include schema and data
   compatibility in rollback.
4. **Recovery decision.** Check the affected user operation and service health.
   If recovery fails, follow the actual escalation policy and name the contact
   and information to provide.

Walk through both a recovery and a failed intermediate check. For instance,
show where to resume diagnosis when metrics recover but users still cannot
complete the operation. Record ownership, verification scope, and untested commands.
