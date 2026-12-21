# Update Log

## 2026-12-02
* **Update**: `ma:buffer-line` (`geometry_functions.xsl`) now uses `idiv`
  instead of `div` for its two `to` ranges. In SaxonJS, `count(…) div 2` is
  an `xs:decimal`, which `to` rejects (`XPTY0004`). R.36, R.43 and R.4-A
  could crash in SaxonJS, and R.36 did in the Node.js example, while Saxon
  for Java and saxonche passed. In SaxonJS, 24 of the 48 R.4/R.36/R.43
  fixtures crashed before the fix; all pass after it.
  Added the decision [integer-division-idiv](./decisions/integer-division-idiv.md)
  and updated [R.36](./rules/R.36.md), [R.43](./rules/R.43.md) and
  [xsl-function-libraries](./architecture/xsl-function-libraries.md).

## 2026-12-01
* **Update**: objects with Status VERWIJDERD no longer count as connected:
  the connectivity index leaves them out (R.20, R.22, R.23, R.25, R.26,
  R.39) and R.21 skips them as end points (`ma:is-verwijderd`). The rules
  still check a VERWIJDERD object itself when it is in scope. Added the
  decision [verwijderd-objects-not-connected](./decisions/verwijderd-objects-not-connected.md)
  and updated the pages of those seven rules,
  [connectivity-index-and-geometry-caching](./decisions/connectivity-index-and-geometry-caching.md)
  and [xsl-function-libraries](./architecture/xsl-function-libraries.md).
  [scope-coverage-tests](./testing/scope-coverage-tests.md) now notes that the
  scope template's shared ID `0000` crashes the connectivity index.
* **Update**: R.26 reads the required number of cables per Functie from the
  new `MofFunctieVereisteVerbindingen` config list
  (`ma:required-connections-for-mof-functie`), which replaces the
  `MofFuncties` categories and `ma:map-mof-functie`. It covers the LSmof
  functies AANSLUIT AFTAK, AFTAK EINDMOF, AFTAK NIET SPLITSEND and COMBI LS
  OV. The "aftak op bestaande kabel" case and its message
  `existing-cable-not-connected-to-new-cable` were removed, and the Eaardmof
  assert got its own message `eaardmof-not-connected-to-eaarddraad`.
  Regenerated [R.26](./rules/R.26.md) and updated
  [sys-config](./config/sys-config.md),
  [localization-messages](./config/localization-messages.md) and
  [xsl-function-libraries](./architecture/xsl-function-libraries.md).

## 2026-11-27
* **Update**: removed every reference to files that are not tracked in git
  (`COORD_PARSING_BENCHMARK.md`, `benchmark.sh`, `benchmark.xml`, the
  `dist_*` snapshots) from
  [connectivity-index-and-geometry-caching](./decisions/connectivity-index-and-geometry-caching.md),
  [geometry-parse-caching](./decisions/geometry-parse-caching.md),
  [coord-representation-array-vs-node](./decisions/coord-representation-array-vs-node.md)
  and the 2026-07 entries of this log. The measurements stay, attributed to
  a local stress-test document.
* **Migration**: bundle moved from OKF v0.2 to v0.3 (`okf_version: "0.3"`).
  Fixed the in-bundle `sources` paths in
  [geometry-parse-caching](./decisions/geometry-parse-caching.md) and
  [coord-representation-array-vs-node](./decisions/coord-representation-array-vs-node.md),
  which pointed to files without their `.md` extension.
  Merged the `2026-10-29 (n)` log headings into one `2026-10-29` date heading.
* **Update**: R.23 again excludes the cable under check from its connected
  cables by node identity (`not(. is $kabel)`); the code-review commits on
  2026-11-24 had made this a value comparison (`!=`), and the MSkabel branch
  already compared with `ne`. Noted in [R.23](./rules/R.23.md).

## 2026-11-24
* **Update**: R.23 and R.25 take the Functie of the LSmof into account
  (issue #121). R.23: AANSLUIT AFTAK lets Subnettype and Spanningsniveau
  differ, COMBI LS OV lets Spanningsniveau differ, and an LSkabel at an
  AFTAK EINDMOF must be DISTRIBUTIE (new message
  `cable-at-mof-functie-has-wrong-subnettype`). R.25: AANSLUIT AFTAK and
  COMBI LS OV skip the equal-phase and split checks. Updated
  [R.23](./rules/R.23.md) and [R.25](./rules/R.25.md).

## 2026-11-10
* **Update**: removed the fictional test version `v12`. Everything `v12.1`
  included from it (patterns, abstract patterns, the fixtures and SVGs of 37
  rules, `xsl_functions/`) moved into `v12.1/`, its includes are local, and
  every rule's `laatstGewijzigd` is `v12.1`. `v12`'s `R.44` and `R.15`
  override were dropped; its registry entry and `sys_config` block were
  removed. Repointed every `v12/` resource and source path to `v12.1/`
  (all rule pages, the decisions and config pages, the testing pages) and
  updated [multiversion-model](./decisions/multiversion-model.md),
  [multiversion-plan](./architecture/multiversion-plan.md) (steps 5.7, 7 and 9),
  [rule-catalog](./architecture/rule-catalog.md),
  [version-registry](./config/version-registry.md),
  [xsl-function-libraries](./architecture/xsl-function-libraries.md),
  [schematron-layering](./architecture/schematron-layering.md) and the
  [rules index](./rules/index.md).

## 2026-11-09
* **Update**: the GitHub Pages deployment's `index.html` no longer redirects
  to the latest version's rule catalog; it lists every registered version's
  `NLCSValidatieRegels.html`, newest first, generated by the new
  `scripts/generate_pages_index.sh`. The whole repository is still uploaded.
  Updated [ci/workflows](./ci/workflows.md).
* **Update**: `scripts/check_rule_coverage.sh` now also fails when a rule's
  concrete pattern is not included from the version folder named by its
  `laatstGewijzigd` (exact match; abstract patterns are not checked). Set
  R.13 and R.15 in the `v12.1` catalog to `v12.1`, since `v12.1` has its own
  patterns for them. Updated [coverage-checks](./testing/coverage-checks.md),
  [rule-catalog](./architecture/rule-catalog.md) and the
  [rules index](./rules/index.md).

## 2026-11-05
* **Update**: added the required `laatstGewijzigd` element to every
  `validatieRegel` in the rule catalog: the NLCS++ XSD version in which the
  rule was last changed. `doc/NLCSValidatieRegels.xsd` gained
  `XsdVersieType` (pattern `v[0-9]+(\.[0-9]+)*`); all rules in `v12/` and
  `v12.1/` are set to `v12` for now. The HTML shows it as a
  "Laatst gewijzigd" row. New concept
  [rule-catalog](./architecture/rule-catalog.md); updated the
  [architecture](./architecture/index.md) and [rules](./rules/index.md) indexes.
* **Update**: versions are now **NLCS++ versions** instead of software
  releases: one rule folder per NLCS++ version. `v2026.1.0/` → `v12.1/`,
  the fictional `v9999.1.0/` → `v12/`, and the inheritance is flipped:
  shared patterns, abstract patterns, fixtures, SVGs and `xsl_functions/` now
  live in `v12/`, and `v12.1` keeps only its own `R.13`, original `R.15` and
  the two abstract patterns only they use. Rule changes within an NLCS++
  version are made in place; the software release number only exists as
  the git tag. `configuration/versions.xml` now holds only `id`
  (`nlcspp` and `released` dropped), `versions.sh` lost the alias resolution,
  `latest [xsd]`, `list --released` and `base`, and every version is bundled.
  Rule validation reports are byte-identical before and after. Known
  consequence: `validate_test_data_xsd.sh v12` fails, because the inherited
  12.1 fixtures are now checked against XSD 12. Updated
  [multiversion-model](./decisions/multiversion-model.md),
  [multiversion-plan](./architecture/multiversion-plan.md),
  [version-registry](./config/version-registry.md),
  [build-and-release](./architecture/build-and-release.md),
  [ci/workflows](./ci/workflows.md), [sys-config](./config/sys-config.md),
  [schematron-layering](./architecture/schematron-layering.md),
  [xsl-function-libraries](./architecture/xsl-function-libraries.md), the
  directory indexes, and every concept whose `resource`/`sources` pointed
  into `v2026.1.0/`.

## 2026-11-04
* **Fix**: the `Deliverables` release workflow. It uploaded the stale `xsd/`
  path instead of `schemas/`, and added scope checks to the latest version
  only, which breaks once that version inherits from an older one. It now adds
  scope checks to every version, compiles every released version and runs
  `bundle.sh` without an argument.
* **Update**: release packaging decided — one zip with every released
  version. `bundle.sh` bundles all of them, starts from an empty `dist/`, fails
  on a missing compiled schema and ships a `versions.xml` without unreleased
  versions. Updated [build-and-release](./architecture/build-and-release.md),
  [multiversion-model](./decisions/multiversion-model.md) (open question closed),
  [multiversion-plan](./architecture/multiversion-plan.md) and
  [ci/workflows](./ci/workflows.md).

## 2026-11-02
* **Update**: XSL function libraries are now **version-managed**:
  root `xsl_functions/` → `v2026.1.0/xsl_functions/` (including
  `version_functions.xsl`); `v9999.1.0` inherits them via
  `../../../v2026.1.0/xsl_functions/…` includes in its `main.sch`, while
  `v2026.1.0` includes its own as `../../xsl_functions/…`. The libraries load
  `../../configuration/`, `../../localization/` and
  `../../<active_version>/doc/`. `bundle.sh` copies the function libraries of
  every version a bundled `main.sch` includes them from. The decision that the
  libraries stay one backwards-compatible shared copy is replaced
  ([multiversion-model](./decisions/multiversion-model.md)); also updated
  [xsl-function-libraries](./architecture/xsl-function-libraries.md) (retitled),
  [architecture index](./architecture/index.md),
  [schematron-layering](./architecture/schematron-layering.md),
  [compilation-pipeline](./architecture/compilation-pipeline.md),
  [build-and-release](./architecture/build-and-release.md),
  [multiversion-plan](./architecture/multiversion-plan.md) and the concepts
  citing a function library (sources now point to `v2026.1.0/xsl_functions/`).
* **Update**: repository restructured to **one root folder per version**
  (`v2026.1.0/`, `v9999.1.0/`). `rules/<v>/` → `<v>/rules/` (`main.sch`,
  `patterns/`, `abstract_patterns/`, generated `transpiled_phases/`,
  `abstract_patterns_scope_checks/`, `main_scope_checks.{sch,xsl}`);
  `doc/<v>/NLCSValidatieRegels.{xml,html}` → `<v>/doc/`;
  `test/rule_validation_data/<v>/`, `test/scope_validation_data/<v>/` →
  `<v>/test/…`; `assets/` → `<v>/assets/`; generated
  `rule_validation_reports`, `validation_test_results`, `scoped_objects`,
  `scoped_objects_reports` → under `<v>/`; `rules/xsl_functions/` →
  root `xsl_functions/`. Shared tooling (`doc/NLCSValidatieRegels.{xsl,css,xsd}`,
  `configuration/`, `localization/`, `transformations/`, `wrappers/`,
  `scripts/`, `schemas/`, `test/XMLValidation.java`) stays at the root.
  `main.sch` includes `../../../xsl_functions/` and inherits with
  `../../<v>/rules/{patterns,abstract_patterns}/…`; `dist/` now mirrors the
  repo layout (`dist/xsl_functions/`, `dist/<v>/rules/transpiled_phases/main_scope_checks.xsl`,
  `dist/<v>/doc/`). All remaining `validation_schemas/…`/`v12` paths in
  the bundle were mapped to the new layout as well.
  Changed: [multiversion-model](./decisions/multiversion-model.md) (new
  "Repository layout" section), [multiversion-plan](./architecture/multiversion-plan.md),
  [compilation-pipeline](./architecture/compilation-pipeline.md),
  [build-and-release](./architecture/build-and-release.md),
  [schematron-layering](./architecture/schematron-layering.md),
  [xsl-function-libraries](./architecture/xsl-function-libraries.md),
  [workflows](./ci/workflows.md) (rewritten for the single `CI.yml` with jobs
  plus `Deliverables.yml` and `DeployWithGhPages.yml`),
  [version-registry](./config/version-registry.md) (`versions.sh rules`
  replaces the no longer existing `sources`),
  [sys-config](./config/sys-config.md),
  [user-config](./config/user-config.md),
  [localization-messages](./config/localization-messages.md),
  [scope-severity-model](./domain/scope-severity-model.md),
  [nlcs-plus-plus](./domain/nlcs-plus-plus.md), all
  [testing](./testing/index.md) concepts, the five decisions citing
  `xsl_functions` ([connectivity-index-and-geometry-caching](./decisions/connectivity-index-and-geometry-caching.md),
  [coord-representation-array-vs-node](./decisions/coord-representation-array-vs-node.md),
  [distance-precision-rounding](./decisions/distance-precision-rounding.md),
  [geometry-parse-caching](./decisions/geometry-parse-caching.md),
  [scope-bound-vs-scopeless-rules](./decisions/scope-bound-vs-scopeless-rules.md)),
  and every [rule](./rules/index.md) concept (`resource` and `sources` now
  point into `v2026.1.0/rules/` and `v2026.1.0/doc/`). Also removed
  leftover merge-conflict markers around the 2026-10-29 (3)/(2) entries,
  keeping both entries unchanged.

## 2026-10-30
* **Update**: [compilation-pipeline](./architecture/compilation-pipeline.md),
  [multiversion-plan](./architecture/multiversion-plan.md),
  [multiversion-model](./decisions/multiversion-model.md),
  [build-and-release](./architecture/build-and-release.md) — all compiled
  output of a version (per-rule phases and `main_scope_checks.xsl`) goes
  to `validation_schemas/<version>/transpiled_phases/` (git-ignored),
  replacing `validation_schemas/phases_transpiled_<version>/`; `main.sch`
  includes the function libraries as `../../xsl_functions/`. The bundle
  puts `main.xsl` at `dist/src/base/<version>/main.xsl` and the catalog at
  `dist/doc/<version>/`, where the function libraries look for it.

## 2026-10-29
* **Update**: [multiversion-model](./decisions/multiversion-model.md) —
  abstract-pattern includes in `main.sch` always name a version folder
  (`../v2026.1.0/abstract_patterns/…`), also for a version's own files;
  applied to `v2026.1.0` and `v9999.1.0`.

* **Update**: [multiversion-model](./decisions/multiversion-model.md),
  [version-registry](./config/version-registry.md),
  [multiversion-plan](./architecture/multiversion-plan.md) — the version is
  detected from the root's `VersieNummer` attribute instead of
  `xsi:schemaLocation`. Every test XML now declares `VersieNummer` (its
  version's `nlcspp`), checked by `validate_test_data_xsd.sh`. The
  fictional `v9999.1.0` now targets NLCS++ `12` instead of `12.1`.

* **Update**: [version-registry](./config/version-registry.md) — scripts no
  longer default to the newest released version: the version argument is
  required (`versions.sh resolve` fails without one), and the workflows
  pass it explicitly.

* **Update**: [version-registry](./config/version-registry.md) — the
  `xsd` attribute in `configuration/versions.xml` is renamed to `nlcspp`
  (the NLCS++ / NLCS_Netbeheer XSD version a rule-set version targets).
  The `versions.sh xsd`/`xsds` commands keep their names.

## 2026-10-28
* **Update**: [multiversion-model](./decisions/multiversion-model.md) —
  sharing between versions is now done with **explicit includes**: every
  version's `main.sch` includes each rule and abstract pattern by path,
  from its own folder or from an older released version
  (`../v2026.1.0/patterns/R.1.sch`). Replaces the `base`-attribute model
  and the `resolved_<version>` resolve step. A rule's test data comes from
  the folder its pattern is included from; fix renames rewrite include
  paths; CI checks every `main.sch`.
* **Add**: [multiversion-plan](./architecture/multiversion-plan.md) (draft) —
  remaining implementation steps 5–9 under the explicit-include model.
* **Update**: [version-registry](./config/version-registry.md) — no `base`
  attribute; `versions.sh base` replaced by `sources`.

## 2026-10-27
* **Add**: [multiversion-model](./decisions/multiversion-model.md) (draft) —
  team decisions on rule-set versioning: `vYEAR.RELEASE.FIX` folders (renamed on fix),
  many-to-one mapping onto XSD versions, `v2026.1.0` as base with
  pattern-file overrides, per-version catalog and `sys_config` block,
  auto-detection from `xsi:schemaLocation` with an optional `version`
  parameter, and CI over all versions.
* **Update**: [build-and-release](./architecture/build-and-release.md) no
  longer claims versions are `v12` folders; links to the new decision.
* **Add**: [version-registry](./config/version-registry.md) (draft) —
  `configuration/versions.xml`, the `scripts/versions.sh` helper
  and `version_functions.xsl`. All scripts and both workflows now read
  the version from the registry instead of hardcoding `v2026.1.0`; the
  `version` parameter accepts full ids and `vYEAR.RELEASE` aliases.
* **Update**: [sys-config](./config/sys-config.md),
  [xsl-function-libraries](./architecture/xsl-function-libraries.md) and
  [scope-severity-model](./domain/scope-severity-model.md) — `sys_config.xml`
  now has one `<version id="…">` block per version, selected through
  `$active_version` (declared in each version's `main.sch`); the rule
  catalog moved to `doc/<version>/NLCSValidatieRegels.xml` (XSD, XSL and
  CSS stay shared in `doc/`). The catalog paths in the other concepts
  (rules, testing, CI) are still the old ones.

## 2026-10-19
* **Update**: `verplichte_waarde` checks that used the `attribute-not-present`
  message now report every missing attribute of an object in one failed
  assert (e.g. `kabel-has-required-attributes`), with the names as
  `<attribute>` elements in a new `missing-attributes` property, built by
  `ma:missing-attributes` in `helper_functions.xsl`. Single-attribute checks
  keep their assert ids, including [R.40](./rules/R.40.md)'s Volgnummer check
  in `bestand/`. R.5 and R.29 (GisId/AssetId, `property-required-for-statuses`)
  are unchanged. Messages come from
  `ma:missing-attributes-message` (new `attributes-not-present` for several);
  see [localization-messages](./config/localization-messages.md). Compatible
  with both SchXslt 1 and SchXslt2, so no `<group>`.

## 2026-08-26
* **Update**: Removed the non-OKF `published`, `editor`, `date`, and
  `dateCreated` frontmatter fields (added in a prior commit for Wiki.js
  compatibility) from all 56 concept files, so frontmatter is strictly
  OKF v0.2 fields. Wiki.js can no longer consume these files directly as
  page frontmatter — that compatibility was intentionally dropped.
  `generated.by`/`generated.at` updated to reflect this edit.

## 2026-07-27
* **Update**: Adopted the `array(xs:double)` coordinate representation
  investigated earlier the same day — see
  [coord-representation-array-vs-node](./decisions/coord-representation-array-vs-node.md)
  (now updated with an adoption record). Re-applied the
  same already-verified 3-file change (`helper_functions.xsl`,
  `geometry_functions.xsl`, `connectivity_functions.xsl`) to the committed
  source, re-confirmed identical fixture PASS/FAIL and the identical
  7388-assert stress-test SVRL count, then rebuilt the real `dist/` and
  reconfirmed the ~7.3s figure (5 runs, ~7.6s mean) on the actual shipped
  artifact rather than just the investigation's snapshot copy. Cross-linked
  from [xsl-function-libraries](./architecture/xsl-function-libraries.md).

## 2026-07-27
* **Update**: Investigated whether `Coord`-element-node coordinate parsing
  costs performance vs. a flat `array(xs:double)` representation, independent
  of the memoized-cache/connectivity-index architecture — see
  [coord-representation-array-vs-node](./decisions/coord-representation-array-vs-node.md).
  Controlled stress-test comparison (same 41 rules, same caching,
  only representation differs): 11.00s → 7.30s, a 33.6% reduction — a real,
  not-yet-acted-on cost. The experimental array-based code was reverted after
  benchmarking. Cross-linked from
  [xsl-function-libraries](./architecture/xsl-function-libraries.md) and
  [decisions/index](./decisions/index.md).

## 2026-07-10
* **Update**: Memoized `ma:parse-point`/`ma:parse-line`/`ma:parse-area` in
  `helper_functions.xsl` via lazily-built per-node caches — see
  [geometry-parse-caching](./decisions/geometry-parse-caching.md). Found while
  investigating a proposed quad tree for the remaining connectivity-index
  cost: [R.21](./rules/R.21.md)'s uncached endpoint scan was actually the
  dominant remaining cost, not the points×lines comparison the quad tree
  would have targeted. Stress-test benchmark: 27s → 10s,
  identical SVRL output (7389 asserts) and identical fixture PASS/FAIL
  across all 41 rules. Cross-linked from
  [connectivity-index-and-geometry-caching](./decisions/connectivity-index-and-geometry-caching.md),
  [R.21](./rules/R.21.md), and [xsl-function-libraries](./architecture/xsl-function-libraries.md).

## 2026-07-08
* **Creation**: Established the OKF bundle documenting the NLCS++ content-validation rule set — [domain](./domain/index.md) concepts, all 37 [rules](./rules/index.md), the [architecture](./architecture/index.md) of the Schematron/XSLT pipeline, [configuration](./config/index.md), [testing](./testing/index.md), [CI/CD](./ci/index.md), and two [decisions](./decisions/index.md) recovered from git history.
* **Update**: Added the [connectivity_functions.xsl](./architecture/xsl-function-libraries.md) shared touch index and the [connectivity-index-and-geometry-caching](./decisions/connectivity-index-and-geometry-caching.md) decision documenting the ~5x validation speedup for [R.20](./rules/R.20.md), [R.22](./rules/R.22.md), [R.23](./rules/R.23.md), [R.25](./rules/R.25.md), [R.26](./rules/R.26.md), and [R.39](./rules/R.39.md); cross-linked from those rule concepts.
