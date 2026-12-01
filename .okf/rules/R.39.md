---
type: Validation Rule
title: R.39 — Mof verbonden kabels gelijk verbindingnummer
description: Checks that MS/LSkabel objects physically connected to a MS/LSmof share that mof's Verbindingnummer value.
resource: v12.1/rules/patterns/R.39.sch
tags: inhoud-waarde
generated:
  by: claude-code/opus-5-5
  at: "2026-12-01T11:47:12Z"
sources:
  - resource: "../../v12.1/doc/NLCSValidatieRegels.xml"
    title: "NLCS Validatieregels catalog"
  - resource: "../../v12.1/rules/abstract_patterns/inhoud_waarde/mof_verbonden_kabels_gelijk_verbindingnummer.sch"
    title: "mof_verbonden_kabels_gelijk_verbindingnummer.sch"
---

# Overview

A mof (cable joint) and the cables that connect to it should belong to the same logical connection, so this rule requires that every LSkabel/MSkabel whose geometry touches an LSmof/MSmof's point geometry has the same Verbindingnummer as that mof.

# Details

- soort: Inhoud waarde
- validatieObjecten: LSmof, MSmof
- Condition: for an LSmof, the set of LSkabel objects whose line geometry touches the mof's point geometry (`ma:point-touches-line`) must all have `Verbindingnummer` equal to the mof's `Verbindingnummer`; the same check is applied for MSmof against connected MSkabel objects.
- Cables with Status VERWIJDERD are ignored, so their Verbindingnummer is not compared; see [verwijderd-objects-not-connected](../decisions/verwijderd-objects-not-connected.md).

The abstract pattern emits the `connected-cables-have-different-verbindingnummer` message from the message catalog; see [localization-messages](../config/localization-messages.md). This rule complements [R.23](./R.23.md), which also checks Verbindingnummer consistency across connected cables.

The mof-to-kabel touch check is served by a shared connectivity index rather than a per-rule scan; see [connectivity-index-and-geometry-caching](../decisions/connectivity-index-and-geometry-caching.md).

Severity for this rule varies by scope; see [scope × severity matrix](../domain/scope-severity-model.md) for the exact values.
