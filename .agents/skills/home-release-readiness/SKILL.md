---
name: home-release-readiness
description: Verify release artifacts, publication, staged rollout, and recovery from a consumer's perspective. Skip for routine edits and commits.
---

# Judge readiness using the artifact users will receive

Confirm repository, revision, version, destination or environment, and supported
platforms. For preparation alone, stop at the prepublication decision. Carry
forward existing publication authorization for the specified target.

## Before publication

1. Inspect the actual archive, crate, binary, or image and its required files.
   Match required checks to that artifact and confirm it has not been replaced
   since the build.
2. Isolate home, settings, and credentials. Install from the artifact and
   exercise the affected user operation. Report development-binary results
   separately. For crates, also use the package's existing dry-run procedure.
3. Map recovery for code, configuration, stored data, and external side effects.
   Check [mixed-version compatibility](../home-data-shape-contract/SKILL.md)
   and retries. Base rollout stages and stop conditions on user impact and
   available telemetry.

## Reconcile publication

After a lost response, query the target version. Retrieve it if registered,
monitor if pending, and consider a safe retry only after confirming absence.
Hold further submissions while the result is unobservable.

After publication, retrieve the requested version or identify the running
version. Repeat the changed operation as a consumer. Report readiness,
publication status, consumer verification, and remaining risks separately.
