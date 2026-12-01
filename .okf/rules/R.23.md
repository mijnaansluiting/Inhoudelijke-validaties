---
type: Validation Rule
title: R.23 — Verbonden kabels juiste kenmerken
description: Checks that cables connected to each other via a joint share the same value for a set of key attributes.
resource: v12.1/rules/patterns/R.23.sch
tags: netlogica
generated:
  by: claude-code/opus-5-5
  at: "2026-12-01T11:47:12Z"
sources:
  - id: issue-121
    resource: "https://github.com/mijnaansluiting/Inhoudelijke-validaties/issues/121"
    title: "NB Validatie: onterechte melding op subnettype"
  - resource: "../../v12.1/doc/NLCSValidatieRegels.xml"
    title: "NLCS Validatieregels catalog"
  - resource: "../../v12.1/rules/abstract_patterns/netlogica/verbonden_kabels_juiste_kenmerken.sch"
    title: "verbonden_kabels_juiste_kenmerken.sch"
---

# Overview

Cables spliced together through a joint represent one continuous circuit, so certain descriptive attributes must be identical across the splice; a mismatch signals a data-entry error or an inconsistent circuit definition.

# Details

- Rule category (`soort`): Netlogica
- Applies to (`validatieObjecten`): LSkabel, MSkabel
- For each MSkabel/LSkabel, the joints (MSmof/LSmof) touching its line are found, and then all other cables of the same type touching one of those joints are collected as "connected cables". The cable under check is left out of
  that set by node identity (`not(. is $lskabel)`), not by comparing values:
  `!=` or `ne` compare the cables' text content, so another cable with exactly
  the same content would also be dropped and never compared.
- The rule compares the following attributes of the cable against each connected cable, and reports the distinct mismatching values found:
  - Bedrijfstoestand
  - Subnettype
  - Verbindingnummer
  - Spanningsniveau
- Each attribute is checked with a separate assertion, so a mismatch on one attribute does not suppress the check of the others.
- For LSkabel, the Functie of each connecting LSmof relaxes some comparisons:[^issue-121]

  | Functie LSmof  | Subnettype    | Spanningsniveau |
  |----------------|---------------|-----------------|
  | AANSLUIT AFTAK | May differ    | May differ      |
  | COMBI LS OV    | Must be equal | May differ      |
  | Other / none   | Must be equal | Must be equal   |

  Bedrijfstoestand and Verbindingnummer must always be equal. The relaxation is applied per mof: a cable with an AANSLUIT AFTAK on one end and a VERBINDING on the other is still fully compared to the cable behind the VERBINDING.
- An LSkabel connected to an LSmof with Functie AFTAK EINDMOF must have Subnettype DISTRIBUTIE (the mof itself is AANSLUITNET).
- MSkabel is unaffected: no MSmof Functie relaxes a comparison.
- Moffen and cables with Status VERWIJDERD are ignored, so a removed cable behind a mof is not compared; see [verwijderd-objects-not-connected](../decisions/verwijderd-objects-not-connected.md).

See [R.39](./R.39.md), which also validates a shared attribute — Verbindingnummer — across connected cables/joints. The mof/kabel touch relationship this rule composes (touch, then touch-via-mof) is served by a shared connectivity index rather than a per-kabel rescan; see [connectivity-index-and-geometry-caching](../decisions/connectivity-index-and-geometry-caching.md).

Severity for this rule varies by scope; see [/domain/scope-severity-model.md](../domain/scope-severity-model.md) for the full scope×severity matrix.

[^issue-121]: Table "Uitgangspunt: kenmerken van de kabels per Functie LSmof" in issue #121.
