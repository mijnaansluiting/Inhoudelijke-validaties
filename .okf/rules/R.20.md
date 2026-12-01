---
type: Validation Rule
title: R.20 — Topologie punt objecten Elec
description: Checks that Elec point objects are geometrically connected to the correct cable type and do not float unconnected.
resource: v12.1/rules/patterns/R.20.sch
tags: topologie
generated:
  by: claude-code/opus-5-5
  at: "2026-12-01T11:47:12Z"
sources:
  - resource: "../../v12.1/doc/NLCSValidatieRegels.xml"
    title: "NLCS Validatieregels catalog"
  - resource: "../../v12.1/rules/abstract_patterns/topologie/topologie_punt_objecten_elec.sch"
    title: "topologie_punt_objecten_elec.sch"
---

# Overview
This rule verifies that point objects (Geometry of type `gml:Point`) in the electrical network are not left floating in space, but touch a cable line of the correct voltage class — medium-voltage points must connect to a medium-voltage cable, and low-voltage points must connect to a low-voltage cable.

# Details
- Rule category (`soort`): Topologie.
- Applies to (`validatieObjecten`): Eaardmof, LSmof, LSoverdrachtspunt, MSmof, MSoverdrachtspunt, OVLoverdrachtspunt.
- Condition: a point object may not float; it must be connected to the correct kabel:
  - `MSmof` and `MSoverdrachtspunt` must be connected to an `MSkabel` — the pattern parses the point's `Geometry` and asserts (`point-connected-to-kabel`) that it touches at least one `MSkabel/Geometry` line.
  - `Eaardmof`, `LSmof`, `LSoverdrachtspunt`, and `OVLoverdrachtspunt` must be connected to an `LSkabel` — the same assertion is checked against `LSkabel/Geometry` lines.
- A cable with Status VERWIJDERD doesn't count, so a point object that only touches a removed cable is not connected; see [verwijderd-objects-not-connected](../decisions/verwijderd-objects-not-connected.md).

This point-to-cable topology check is complemented by [R.21](./R.21.md), which validates the cable-side topology (valid end points of a kabel).

Severity for this rule varies by scope; see [scope-severity-model](../domain/scope-severity-model.md) for the full scope×severity matrix.

The abstract pattern emits the `point-not-connected-to-any-line` message from the message catalog when a point object is not touching any line of the expected cable type; see [localization-messages](../config/localization-messages.md).

The point-to-cable touch check itself is served by a shared connectivity index rather than a per-rule scan; see [connectivity-index-and-geometry-caching](../decisions/connectivity-index-and-geometry-caching.md).
