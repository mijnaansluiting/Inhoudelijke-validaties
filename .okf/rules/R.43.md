---
type: Validation Rule
title: R.43 — Lijn Geometrie voor Aanlegtechnieken en nabije objecten
description: Applies the 10 cm–50 m segment-length requirement to every Aaanlegtechniek line, and to the cables, mantelbuizen and aarddraden within 1 m of an Aaanlegtechniek.
resource: v12.1/rules/patterns/R.43.sch
tags: geometrie
generated:
  by: claude-code/opus-5-5
  at: "2026-12-02T12:56:21Z"
sources:
  - id: catalog
    resource: "../../v12.1/doc/NLCSValidatieRegels.xml"
    title: "NLCS Validatieregels catalog"
  - id: pattern
    resource: "../../v12.1/rules/patterns/R.43.sch"
    title: "R.43.sch"
  - id: abstract-pattern
    resource: "../../v12.1/rules/abstract_patterns/geometrie/lijn_geometrie-afstand_van_inmeetpunten_aaanlegtechniek_en_nabije_objecten.sch"
    title: "lijn_geometrie-afstand_van_inmeetpunten_aaanlegtechniek_en_nabije_objecten.sch"
---

# Overview

An Aaanlegtechniek (installation technique, such as a directional drilling)
must be surveyed to the same standard as other lines. Each segment between
consecutive (inmeet)points must be at least 10 cm and at most 50 m long. The
same requirement applies to the lines that run along an Aaanlegtechniek:
cables, mantelbuizen and aarddraden within 1 m of one.[^catalog]

This is the segment-length half of [R.4](./R.4.md) (R.4-A), restricted to
Aaanlegtechnieken and the objects near them.

# Details

- soort: Geometrie
- validatieObjecten: Aaanlegtechniek, Amantelbuis, Eaarddraad, LSkabel, MSkabel
- An Aaanlegtechniek is always checked. Another object is checked only when its
  line is within `max_distance` (1 m) of the line of some Aaanlegtechniek in
  the file, using `ma:line-within-range-of-line`. The 1 m is hard-coded in the
  abstract pattern, not read from [sys-config](../config/sys-config.md).[^abstract-pattern]
  Until 2026-12-02, `ma:line-within-range-of-line` failed with `XPTY0004` in
  SaxonJS, not in Saxon for Java, whenever a file had an Aaanlegtechniek and
  one of the other listed types; see
  [integer-division-idiv](../decisions/integer-division-idiv.md).
- The segment check is `ma:line-segments-not-meeting-length-demands`, the same
  function R.4-A uses. The assert `line-geometry-line-segments-meet-length-demand`
  emits `line-segment-measurement-incorrect` and reports the offending segments
  in the `geometries` property.
- The abstract pattern's context also includes **HSkabel**, which the catalog
  does not list. The fixtures contain no HSkabel, so the
  [object coverage check](../testing/coverage-checks.md) does not notice this
  (observed 2026-11-30).

# Severity

The catalog's scope table gives R.43 its own levels: `–` for Bestaande
Situatie and Definitief Ontwerp, `Waarschuwing` for the three Deelrevisie
scopes and `Fout` for the three Eindrevisie scopes. See the
[scope × severity matrix](../domain/scope-severity-model.md).

The concrete pattern, however, passes rule number **4** to
`ma:rule-severity-within-scope`, while `rule_number` is 43.[^pattern] Scope
membership is therefore R.43's, but the reported severity is R.4's: `Fout` for
Deelrevisie nieuw and Eindrevisie nieuw, `Waarschuwing` for the aangepast and
verlaten scopes. It is not recorded whether this is intentional (observed
2026-11-30).

# Tests

`v12.1/test/rule_validation_data/R.43/` has one passing fixture per listed
type, and two failing fixtures per type (`_line_too_long`, `_line_too_short`).
For LSkabel and MSkabel the failing fixtures are named
`_near_aanlegtechniek_…`, because a cable is only checked next to an
Aaanlegtechniek.

[^catalog]: `validatieRegel nummer="R.43"` in the v12.1 catalog.
[^abstract-pattern]: The `max_distance` and `near_aanlegtechniek` variables of the abstract pattern.
[^pattern]: `<param name="severity" value="ma:rule-severity-within-scope(4, .)"/>` next to `<param name="rule_number" value="43"/>`.
