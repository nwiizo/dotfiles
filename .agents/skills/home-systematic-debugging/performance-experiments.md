# Compare Performance Changes Against the Real Goal

Read for performance tuning or a regression investigation. Reuse current
profiles and benchmark tooling. `hyperfine`, when installed, is useful for
repeatable local commands; use the project's load runner and profiler for
service behavior. Tool availability is not a reason to install another stack.

Define the user outcome, correctness constraints, and primary metric before
tuning. Record baseline revision/diff, workload, hardware, network, concurrency,
cache/warmup state, run duration, and error rate. Distinguish service time from
queueing, retries, end-to-end latency, throughput, and total resource use.

Choose a hypothesis and a measurement that could disprove it. Profile the path
that determines completion, including the client, database, network, storage,
and load generator. Low server CPU alone does not locate the bottleneck.
Boundary-value probes can establish undocumented behavior in a permitted test
environment; passing observed samples does not establish the complete contract.

Prefer one attributable change per comparison. If multiple changes are needed
together, record them as a bundle and avoid crediting each individually.
Compare equivalent workloads and conditions; alternate baseline/candidate runs
when drift matters. Repeat when natural variation can change the conclusion,
but respect the run's budget and stop when additional runs cannot resolve it.

Report the number of runs, a representative value, and the spread, rather than
only the best result. Do not select only favorable baseline/candidate samples.
If observed variation is comparable to the claimed improvement, mark the effect
unresolved and keep the known-good choice unless other evidence justifies it.
An inconclusive measurement is a result, not a reason for unlimited retries.

Check correctness independently of speed: API/output compatibility, errors,
data persistence, validation/security properties, and affected real user flows.
Do not improve a synthetic score by dropping legitimate work or weakening
required checks. A limited fixture can miss malformed inputs or recovery cases.

Record temporary profiling/debug settings and their overhead. Where removing
instrumentation changes measured behavior, validate the intended setting and
retain the evidence needed to reproduce the comparison. Recovery should restore
only changes owned by this experiment, preserving the user's work.

Adapted from the measurements, uncertainty, debug overhead, and restart checks
reported in [ISUCON2026 competition-day account](https://zenn.dev/luvtechno/articles/isucon2026-competition-day)
(read 2026-11-07). The general workflow above is an inference from that account;
its competition-specific response delays and error handling are not defaults.
