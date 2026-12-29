---
name: home-observability-design
description: Design or review metrics, logs, traces, SLIs, and SLOs for an operational decision. Check missing data and misleading signals.
---

# Identify who will act on the observation

Read current instrumentation and operating procedures. Name two states worth
distinguishing and the action each should trigger. If success is unclear,
trace [project goals](../project-goals/SKILL.md) to the user outcome.

## Define the events

Separate acceptance, attempts, processing completion, and receipt by the user.
For GraphQL, compare HTTP status with application outcomes, including responses
that contain both data and errors.

| Question | Design and verification |
|---|---|
| How often does this happen? | Match population, window, and exclusions in the numerator and denominator. Distinguish zero traffic, missing data, and failure |
| What happened to one operation? | Log transitions. Cross-check metrics that can improve in isolation, such as latency alongside rejected requests |
| Where did it wait? | Use parent spans and links according to causality for retries and batches. Check Rust span attachment across await points |

Restrict label values and count combinations, histogram buckets, and instances.
Keep request IDs, user IDs, raw URLs, and email addresses out of metric labels.
For logs and spans, check purpose, confidentiality, length, allowed characters,
and cardinality. Authenticated requests can still carry untrusted headers.
Length limits alone cannot bound the number of distinct values.

## For latency and cancellation

- Find failures before observation starts, such as authentication, extraction,
  or resource waits. Name durations for their actual boundaries. Distinguish an
  unreached stage from a zero duration. Synchronize tests with stage entry and
  resource release.
- Observe response creation, delivery, future drop, SQL completion, and resource
  return separately. Dropping a future in a test cannot establish that a real
  disconnect occurred or a database query stopped.
- The difference between starts and finishes includes window edges, in-flight
  work, export loss, and process exits. Correlate records by ID before counting
  cancellations.

## Verify the decision

Isolate test data and notification destinations. Exercise relevant normal,
failed, slow, retry, empty, and telemetry-loss cases. Check generation, receipt
in the shared environment, dashboard aggregation, notification, and response.
Verify attributes arrive before relying on them for aggregation. Record mixed
versions and sampling scope. Biased samples cannot establish the overall
failure rate. Downstream sampling cannot recover traces discarded upstream.

Set SLOs and alert actions from user expectations, operational history, and
ownership. Weigh retention, sampling, application overhead, collection, storage,
and query costs against lost diagnostic ability. Report what operators can
distinguish and remaining blind spots.

When implementation details matter, consult [async tracing](https://docs.rs/tracing/latest/tracing/span/struct.Span.html#in-asynchronous-code),
[OpenTelemetry sampling](https://opentelemetry.io/docs/concepts/sampling/),
or [SLO guidance](https://sre.google/workbook/implementing-slos/).
