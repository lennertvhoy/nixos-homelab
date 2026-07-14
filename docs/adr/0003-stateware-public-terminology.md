# ADR 0003: Adopt Stateware and StateSpec public terminology

**Status:** Accepted
**Date:** 2026-07-14

## Decision

Use **Stateware** for the application category, **State-Centric Engineering**
for the engineering method, and **StateSpec** for the portable workflow
specification in current public and operator-facing language.

Existing `statedd-*` version strings, filenames, script entry points, module
paths, fixture identifiers, and schema identifiers remain compatibility
identifiers. This terminology change does not alter their behavior or the
license grant. A later physical rename requires an explicit compatibility and
migration plan.

Historical worklogs, evidence, and archived plans retain their original wording
so the record remains truthful.

## Consequences

- New user-facing output and generated templates say StateSpec.
- Existing automation continues to use stable paths such as
  `scripts/statedd_audit.py` and `modules/state-dd/`.
- Documentation may describe those paths as legacy compatibility identifiers.
- No private instance data is read or copied as part of this migration.
