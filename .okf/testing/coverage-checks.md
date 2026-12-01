---
type: Test Subsystem
title: Rule and object coverage checks
description: Lightweight cross-checks that every documented rule is implemented, and that a rule's asserts touch the object types it claims to.
resource: scripts/check_rule_coverage.sh
tags: testing
generated:
  by: claude-code/opus-5-5
  at: "2026-11-30T09:32:33Z"
sources:
  - resource: "../../scripts/check_rule_coverage.sh"
    title: "check_rule_coverage.sh"
  - resource: "../../scripts/check_rule_object_coverage.sh"
    title: "check_rule_object_coverage.sh"
---

# Overview

Two small, fast (no external dependencies) consistency checks guard against
a version's rule catalog (`<version>/doc/NLCSValidatieRegels.xml`) and the Schematron
implementation ([schematron-layering](../architecture/schematron-layering.md))
drifting apart:

- **`scripts/check_rule_coverage.sh`** — greps rule numbers out of
  `<version>/doc/NLCSValidatieRegels.xml` (`nummer="R.n"`) and phase ids out of
  `<version>/rules/main.sch` (`id="R.n"`), diffs the two sets, and
  emits GitHub Actions annotations for any rule documented but not
  implemented, or implemented but not documented. It also checks that each
  rule's concrete pattern is included from the version folder named by the
  rule's `<laatstGewijzigd>` (exact match): it takes the folder per phase
  from `scripts/versions.sh rules <version>` and the value per rule from the
  catalog, and emits an error annotation on the `main.sch` include line for
  every mismatch, or on the catalog when a rule has no `laatstGewijzigd`.
  Abstract-pattern includes are not checked, since they are shared between
  rules. See [rule-catalog](../architecture/rule-catalog.md). Runs in the
  first `covered-rules` job of the `CI` workflow (no build step needed) — see
  [ci/workflows](../ci/workflows.md).

- **`scripts/check_rule_object_coverage.sh`** — for each rule's
  [test fixture](./rule-test-fixtures.md) SVRL reports, runs
  `transformations/check_object_coverage.xsl` against
  `<version>/doc/NLCSValidatieRegels.xml` (it reads the failing reports from
  `../<version>/rule_validation_reports/`) to confirm the NLCS object types a rule's
  asserts actually reported on match the `<validatieObjecten>` list declared
  for that rule in the catalog. Posts a coverage table
  (Rule/Expected/Found/Missing/Extra) to `$GITHUB_STEP_SUMMARY` and fails CI
  on any mismatch. Runs as the last step of the `validate-rules` CI job,
  after fixtures have already been validated.

  How it counts: *Found* is the distinct `object-type` property values of
  the rule's failed asserts across **all** its `failing/` reports together.
  Two things follow from this:
  - Every type in `<validatieObjecten>` needs at least one failing fixture in
    which an object of that type is flagged, and no failing fixture may flag
    a type outside the list.
  - The assert must declare `object-type` in its `properties`. Without it
    Found stays empty and every listed type shows up as Missing.

  `passing/` reports are not looked at. A rule whose list is `AlleObjecten`
  or `Document` always counts as covered. That is why
  [R.42](../rules/R.42.md) needed fixtures for 49 types once its
  `AlleObjecten` became an explicit list. Types the abstract pattern's
  context checks but the catalog doesn't list are only caught when a failing
  fixture contains one (see [R.43](../rules/R.43.md)'s HSkabel).
