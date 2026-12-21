---
type: Architecture Component
title: XSL function libraries
description: The versioned custom ma:-namespace XSLT function libraries every rule's logic is built from.
resource: v12.1/xsl_functions/
tags: architecture, xslt
generated:
  by: claude-code/opus-5-5
  at: "2026-12-02T12:56:21Z"
sources:
  - resource: "../../v12.1/xsl_functions/"
    title: "v12.1/xsl_functions/"
---

# Overview

`<version>/xsl_functions/` holds XSLT 3.0 function libraries in a custom
`ma:` (mijnaansluiting) namespace, used by every abstract pattern. They are
version-managed like patterns (see
[multiversion-model](../decisions/multiversion-model.md)): currently only
`v12.1/xsl_functions/` exists, and `v12.1` uses its own copy.
A version's [`<version>/rules/main.sch`](./schematron-layering.md) includes its
own libraries as `../../xsl_functions/…` or an older version's as
`../../../<older version>/xsl_functions/…` (both resolved from the compiled
output in `<version>/rules/transpiled_phases/`).
The libraries load their data relative to their own folder:
`document('../../configuration/…')`, `document('../../localization/messages.xml')`
and `document('../../' || $active_version || '/doc/NLCSValidatieRegels.xml')`,
so an inherited library still reads the catalog of the version being run;
the release `dist/` mirrors this layout so the same paths resolve there.
`version_functions.xsl` (version selection from `configuration/versions.xml`)
lives in the same folder but is not included by any `main.sch`.

The libraries have to run in every Saxon a consumer may use: Saxon for Java,
SaxonC and SaxonJS. CI only runs Saxon for Java, which is more lenient than
the spec in places. For example, it returns an integer from an exact `div`.
Use `idiv` wherever a division must give an integer; see
[integer-division-idiv](../decisions/integer-division-idiv.md).

| File | Purpose |
|---|---|
| `geometry_functions.xsl` | Parses and analyzes GML geometry (`gml:Point`/`gml:Curve`/`gml:Surface`): intersection/containment checks, segment length and angle calculations, distance calculations. The largest library — backs geometric rules like [R.3](../rules/R.3.md), [R.4](../rules/R.4.md), and [R.36](../rules/R.36.md). |
| `config_functions.xsl` | Reads the active version's block of [`configuration/sys_config.xml`](../config/sys-config.md) — decimal precision, allowed-value lists, thresholds, exceptions — e.g. `ma:allowed-inmeetwijzen()` for [R.37](../rules/R.37.md), `ma:mantelbuis-inhoud-asset-max-distance()` for [R.36](../rules/R.36.md), `ma:required-connections-for-mof-functie()` for [R.26](../rules/R.26.md), and the GisId/AssetId exception lookups for [R.5](../rules/R.5.md). |
| `localization_functions.xsl` | Looks up a message by id and language in [`localization/messages.xml`](../config/localization-messages.md) (per the `Language` setting in `configuration/user_config.xml`), substituting `{n}` placeholders with rule-specific values before attaching the text to an `assert`. |
| `rule_scope_functions.xsl` | The scope/severity engine — reads the `<scopes>` section of the active version's catalog, `<version>/doc/NLCSValidatieRegels.xml`, to compute `ma:scope-name`, `ma:rule-severity-within-scope`, and `ma:rule-within-scope-for-object`, matching an object's Tekeningtype/Status/Bedrijfstoestand to one of the 8 scopes. See [scope-severity-model](../domain/scope-severity-model.md). |
| `helper_functions.xsl` | Misc utilities shared across abstract patterns (e.g. object-existence and attribute-presence helpers used by many "verplichte kenmerken" rules, and `ma:is-verwijderd`, used by the connectivity index and [R.21](../rules/R.21.md) to ignore removed objects — see [verwijderd-objects-not-connected](../decisions/verwijderd-objects-not-connected.md)), plus `ma:parse-point`/`ma:parse-line`/`ma:parse-area` — GML coordinate-string parsing, memoized per geometry node via lazily-built XPath maps since [geometry-parse-caching](../decisions/geometry-parse-caching.md), used directly by [R.3](../rules/R.3.md), [R.4](../rules/R.4.md), [R.21](../rules/R.21.md), [R.36](../rules/R.36.md) and transitively by [R.20](../rules/R.20.md)/[R.22](../rules/R.22.md)/[R.23](../rules/R.23.md)/[R.25](../rules/R.25.md)/[R.26](../rules/R.26.md)/[R.39](../rules/R.39.md) via `connectivity_functions.xsl`. Parsed coordinates are `array(xs:double)` values (a point is `array{x, y[, z]}`), not XML element nodes — see [coord-representation-array-vs-node](../decisions/coord-representation-array-vs-node.md) for the ~34% performance benchmark behind that choice. |
| `connectivity_functions.xsl` | A shared mof/overdrachtspunt ↔ kabel/eaarddraad touch index (`ma:touching-kabels`, `ma:touching-moffen`, `ma:touching-kabels-via-moffen`), computed once per run and reused by [R.20](../rules/R.20.md), [R.22](../rules/R.22.md), [R.23](../rules/R.23.md), [R.25](../rules/R.25.md), [R.26](../rules/R.26.md), and [R.39](../rules/R.39.md) instead of each doing its own brute-force scan. Objects with Status VERWIJDERD are left out of the index. See [connectivity-index-and-geometry-caching](../decisions/connectivity-index-and-geometry-caching.md) for why. |
