---
type: Validation Rule
title: R.25 — Verbonden kabels juiste Fase
description: Checks that cables joined at a mof have a Fase combination that is valid for the number of cables connected.
resource: v12.1/rules/patterns/R.25.sch
tags: inhoud-waarde
generated:
  by: claude-code/opus-5-5
  at: "2026-12-01T11:47:12Z"
sources:
  - id: issue-121
    resource: "https://github.com/mijnaansluiting/Inhoudelijke-validaties/issues/121"
    title: "NB Validatie: onterechte melding op subnettype"
  - resource: "../../v12.1/doc/NLCSValidatieRegels.xml"
    title: "NLCS Validatieregels catalog"
  - resource: "../../v12.1/rules/abstract_patterns/inhoud_waarde/verbonden_kabels_juiste_fase.sch"
    title: "verbonden_kabels_juiste_fase.sch"
---

# Overview

The set of Fase values on the cables meeting at a joint must be electrically consistent: cables spliced together must carry the same phase(s), except at a designated 3-phase-to-single-phase transition joint where the phases are expected to split.

# Details

- Rule category (`soort`): Inhoud waarde
- Applies to (`validatieObjecten`): LSmof, MSmof
- Behaviour depends on the number of cables connected to the joint:

  | Cables connected | Requirement |
  |---|---|
  | 1 | No check performed |
  | 2 | Fase of both cables must be equal |
  | 3 | Fase of all three cables must be equal |
  | 4 | One cable must be "3 Fasen"; the other three must together be exactly L1, L2 and L3 (a 3-phase to 3×1-phase transition) |
  | >4 | No check performed |

- Only Fase values within the allowed set ("3 Fasen", "L1", "L2", "L3") are permitted at joints with 2, 3 or 4 connections; any other Fase value present triggers a separate assertion.
- For 4 connections, the rule additionally requires that the four distinct allowed phase values are all represented (i.e., the combined value plus all three split values).
- At an LSmof with Functie AANSLUIT AFTAK or COMBI LS OV the Fase of the connected cables may differ (e.g. an L1 aansluitkabel branching off a 3 Fasen distributiekabel), so the equal-phase and 4-cable split checks are skipped; the allowed-values check still applies, so N still fails.[^issue-121] MSmof is unaffected.
- Cables with Status VERWIJDERD are not counted and their Fase is not compared; see [verwijderd-objects-not-connected](../decisions/verwijderd-objects-not-connected.md).

See [R.26](./R.26.md), which also keys its check off the number of cables connected to a joint. The mof-to-kabel touch check is served by a shared connectivity index rather than a per-rule scan; see [connectivity-index-and-geometry-caching](../decisions/connectivity-index-and-geometry-caching.md).

Severity for this rule varies by scope; see [/domain/scope-severity-model.md](../domain/scope-severity-model.md) for the full scope×severity matrix.

[^issue-121]: Table "Uitgangspunt: kenmerken van de kabels per Functie LSmof" in issue #121.
