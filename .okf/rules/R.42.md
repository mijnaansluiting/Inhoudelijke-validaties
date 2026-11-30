---
type: Validation Rule
title: R.42 — Combinatie NLCS Status en Bedrijfstoestand
description: Checks that an object's Status is allowed for its Bedrijfstoestand (operational state), for the 49 NLCS object types that carry a Bedrijfstoestand.
resource: v12.1/rules/patterns/R.42.sch
tags: bestand
generated:
  by: claude-code/opus-5-5
  at: "2026-11-30T09:32:33Z"
sources:
  - id: catalog
    resource: "../../v12.1/doc/NLCSValidatieRegels.xml"
    title: "NLCS Validatieregels catalog"
  - id: abstract-pattern
    resource: "../../v12.1/rules/abstract_patterns/bestand/combinatie_nlcs_status_en_bedrijfstoestand.sch"
    title: "combinatie_nlcs_status_en_bedrijfstoestand.sch"
  - id: scope-functions
    resource: "../../v12.1/xsl_functions/rule_scope_functions.xsl"
    title: "rule_scope_functions.xsl"
  - id: xsd
    resource: "https://raw.githubusercontent.com/mijnaansluiting/NLCSpp/refs/heads/main/schemas/V12.1/NLCS_Netbeheer.xsd"
    title: "NLCS_Netbeheer.xsd (NLCS++ 12.1)"
  - id: fixtures
    resource: "../../v12.1/test/rule_validation_data/R.42/"
    title: "R.42 test fixtures"
---

# Overview

Which Status (lifecycle of the object in this drawing) an NLCS object may
have depends on its Bedrijfstoestand (operational state). An object that is
VERLATEN (abandoned) cannot be newly designed, and an object that is
VERWIJDERD (removed) can only have Bedrijfstoestand GEEN.[^catalog]

# Details

- soort: Bestand
- Allowed combinations:

| Bedrijfstoestand | Allowed Status |
|---|---|
| IN BEDRIJF | BESTAAND, NIEUW, REVISIE |
| RESERVE | BESTAAND, NIEUW, REVISIE |
| VERLATEN | BESTAAND, REVISIE |
| GEEN | VERWIJDERD |

  The catalog phrases the same table per Status (`Status NIEUW: IN BEDRIJF,
  RESERVE`, …). The abstract pattern reads it per Bedrijfstoestand.[^abstract-pattern]
  Any other Bedrijfstoestand value allows no Status at all, so the object is
  flagged.

- validatieObjecten: the 49 object types whose NLCS++ 12.1 XSD definition has a
  (mandatory) `Bedrijfstoestand` element:[^xsd]
  Aaanlegtechniek, AbeschermingVlak, Akunstwerk, Amantelbuis; Eaarddraad,
  Eaardmof, Eaardpen, Eoliedrukinstallatie, Eoliedrukleiding; all 16 G-objects
  (Gafsluiter … GverticaleBocht); HSkabel, HSmof, HSstation; all 6 KB-objects;
  LSkabel, LSkast, LSmof, LSoverdrachtspunt; MSkabel, MSmof,
  MSoverdrachtspunt, MSstation; OVLoverdrachtspunt; Tbuis, TbuisAppendage,
  Tkabel, Tmof, Toverdrachtspunt, Tstation.
- Not checked: AprojectReferentie, and the object types without a
  Bedrijfstoestand: AmantelbuisInhoud, Amarkeringsobject, Aopmerking,
  AbestandBijlage, Amaaiveldhoogte, AinUittredepunt, Averplaatsing.
- The abstract pattern's `<rule context>` is an explicit union of the same 49
  types (`//nlcs:Aaanlegtechniek | //nlcs:AbeschermingVlak | …`). It has to be
  kept in sync with the catalog's `validatieObjecten` by hand. The
  [object coverage check](../testing/coverage-checks.md) catches a type that is
  in one list but not in the other, as long as the fixtures follow the list.
- The assert `objects-have-allowed-status` emits the
  `invalid-status-for-bedrijfstoestand` message with the Bedrijfstoestand, the
  allowed statuses and the disallowed status. See
  [localization-messages](../config/localization-messages.md).

# Severity

R.42 has soort Bestand, so `ma:rule-within-scope-for-object` always returns
true for it and `ma:rule-severity-within-scope` always returns `Fout`,
whatever scope the object falls in.[^scope-functions] See
[scope-bound-vs-scopeless-rules](../decisions/scope-bound-vs-scopeless-rules.md).
The catalog also lists R.42 as `Fout` in all 8 scopes of the
[scope × severity matrix](../domain/scope-severity-model.md).

This matters for VERWIJDERD + GEEN objects. GEEN is not one of the
Bedrijfstoestanden any scope lists, so a scope-bound rule would never run on
them. R.42 does.

Unlike the other Bestand rules ([R.1](./R.1.md), [R.2](./R.2.md),
[R.35](./R.35.md), [R.40](./R.40.md)), whose context is the file or the
AprojectReferentie, R.42 asserts per object, and reports `object-type` and
`object-id`.

# History

Until 2026-11-30 the context was every child of `NLCSnetbeheer` except
AprojectReferentie, and the catalog listed `AlleObjecten`. An object type
without a Bedrijfstoestand, such as an Amaaiveldhoogte, then had an empty
Bedrijfstoestand, no allowed Status, and was always flagged. The fix limited
both the context and `validatieObjecten` to the 49 types above. It also added
`object-type object-id` to the assert's properties, which the object coverage
check needs.

# Tests

The fixtures[^fixtures] follow the one-flagged-object-per-failing-fixture
convention of [rule-test-fixtures](../testing/rule-test-fixtures.md):

- `failing/mskabel_<case>.xml`: one MSkabel per invalid combination (7 files:
  `bestaand_geen`, `nieuw_geen`, `nieuw_verlaten`, `revisie_geen`,
  `verwijderd_in_bedrijf`, `verwijderd_reserve`, `verwijderd_verlaten`).
- `failing/<object>_verwijderd_in_bedrijf.xml`: one file for each of the other
  48 types, so the object coverage check sees every listed type.
- `passing/bestaand.xml`, `nieuw.xml`, `revisie.xml`, `verwijderd.xml`: all 49
  types in every allowed combination for that Status.
- `passing/object_without_bedrijfstoestand.xml`: an Amaaiveldhoogte, which R.42
  must not check.

[^catalog]: `validatieRegel nummer="R.42"` in the v12.1 catalog.
[^abstract-pattern]: The `allowed_statuses` variable of the abstract pattern.
[^scope-functions]: The `Bestand` branches of `ma:rule-within-scope-for-object` and `ma:rule-severity-within-scope`.
[^xsd]: The `Bedrijfstoestand` element occurs in exactly these 49 element definitions of the 12.1 XSD, each without `minOccurs="0"`.
[^fixtures]: `v12.1/test/rule_validation_data/R.42/`.
