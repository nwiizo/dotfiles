---
name: home-terraform-change-review
description: Review Terraform changes and plans for replacements, permissions, connectivity, downtime, data migration, and recovery from the consumer's perspective.
---

# Trace a plan entry to its operational impact

Confirm account or project, workspace, backend, inputs, Terraform and provider
versions, and source revision. Redact sensitive values. Establish the limits
of stale plans, targeting flags, and unknown values before drawing conclusions.

## Inspect each kind of change

| Plan action | What to inspect |
|---|---|
| Delete or replace | Name and endpoint cutover order, downtime, data backup and recovery, client reconnection |
| Update in place | Who can reach what before and after the change. Trace expanded access and lost connectivity for each consumer |
| Refactor | Map old and new addresses for each `count` or `for_each` instance. Use supported `moved` blocks and verify unintended destroy/create actions disappear |

Keep migration declarations while consumers still need them. Separate config
rollback, state repair, restoration of real data, and consumer reconnection.
Reverting Git or restoring state cannot recover deleted data.

## Support the review

Use `terraform fmt -check` and `terraform validate` for structure and a current
plan for resource effects. With `plan -detailed-exitcode`, 0 means no changes,
1 an error, and 2 changes. Inspect run, setup, and provider behavior before
`terraform test`, which may apply real changes. Review or local editing grants
no authority to apply, import, or mutate state.

For each finding, identify the resource address, relevant change, triggering
condition, impact, and correction or missing check. Label inferences from
configuration when no plan is available.
