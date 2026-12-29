---
name: home-finops-notes
description: Consult local AWS and Google Cloud notes on authentication, billing, and discounts alongside the relevant FinOps investigation skill.
---

# Look up the unresolved cost question

Follow the provider's investigation workflow. Reuse working authentication
and current evidence. Keep investigation read-only. Resource changes and
discount purchases require authorization for the specific target.

| Question | AWS | Google Cloud |
|---|---|---|
| What can this identity read? | [Authentication](references/aws/auth.md) | [Authentication](references/gcp/auth.md) |
| Why do line items and billed amounts differ? | [Cost analysis](references/aws/cost_analysis.md) | [Cost analysis](references/gcp/cost_analysis.md) |
| Which resources warrant investigation? | [Patterns](references/aws/detection_patterns.md) | [Patterns](references/gcp/detection_patterns.md) |
| What usage do existing discounts cover? | [RI and SP](references/aws/ri_sp_gotchas.md) | [CUD and SUD](references/gcp/cud_sud_gotchas.md) |
| Which assumptions belong in the report? | [Reporting](references/aws/reporting.md) | [Reporting](references/gcp/reporting.md) |

These references and the [shared 2026 notes](references/best_practices_2026.md)
record past investigations. Verify prices, product coverage, and restrictions
against current official documentation, the actual contract, and workload.

## Before counting savings

Match the scope, period, currency, cost definition, and discount treatment.
Check billing records, utilization, and owner intent for stopped resources
and recommendations. If rightsizing and a discount cover the same usage,
compute the discount on the usage remaining after rightsizing. Exclude
overlapping amounts from combined totals until you can separate them.

State permissions, aggregation assumptions, and coverage gaps. Distinguish
actual bill reductions from projected savings.
