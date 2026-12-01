---
type: Validation Rule
title: R.26 — Aantal kabels en mof functie
description: Checks that the number of cables connected to a joint matches the number its Functie requires, and that an Eaardmof touches at least one Eaarddraad.
resource: v12.1/rules/patterns/R.26.sch
tags: inhoud-waarde
generated:
  by: claude-code/opus-5-5
  at: "2026-12-01T11:47:12Z"
sources:
  - resource: "../../v12.1/doc/NLCSValidatieRegels.xml"
    title: "NLCS Validatieregels catalog"
  - resource: "../../v12.1/rules/abstract_patterns/inhoud_waarde/aantal_kabels_en_mof_functie.sch"
    title: "aantal_kabels_en_mof_functie.sch"
  - resource: "../../configuration/sys_config.xml"
    title: "sys_config.xml"
  - resource: "../../v12.1/xsl_functions/config_functions.xsl"
    title: "config_functions.xsl"
  - resource: "https://raw.githubusercontent.com/mijnaansluiting/NLCSpp/refs/heads/main/schemas/V12.1/NLCS_Netbeheer.xsd"
    title: "NLCS_Netbeheer.xsd (V12.1), FunctieLSmof and FunctieMSmof"
---

# Overview

A joint's Functie implies how many cables meet there: an end cap has one cable, a straight splice two, a
splitting branch three. For an LSmof or MSmof, this rule compares the number of connected cables with the
number its Functie requires. An Eaardmof has no Functie and only needs to touch at least one Eaarddraad.

# Details

- Rule category (`soort`): Inhoud waarde
- Applies to (`validatieObjecten`): Eaardmof, LSmof, MSmof
- The required number of cables comes straight from the Functie, via
  `ma:required-connections-for-mof-functie` (see the config dependency below):

  | Functie | Required cables | Allowed on (12.1 XSD) |
  |---|---|---|
  | EINDMOF, LOODKOP | 1 | LSmof, MSmof |
  | EINDDOP, EIND GEAARD | 1 | MSmof |
  | AFTAK EINDMOF | 1 | LSmof |
  | VERBINDING | 2 | LSmof, MSmof |
  | ZEGELWIJZIGING, MANTELREPARATIE | 2 | MSmof |
  | AANSLUIT AFTAK, AFTAK NIET SPLITSEND | 2 | LSmof |
  | AFTAK SPLITSEND | 3 | LSmof, MSmof |
  | COMBI LS OV | 3 | LSmof |
  | 3FASE 3x1FASE | 4 | MSmof |

- Assertions:

  | Assert id | Context | Fires when | Message |
  |---|---|---|---|
  | `mof_required_amount_of_cables_unknown` | LSmof, MSmof | The Functie is not in the config | `cable-amount-unknown` |
  | `mof_connected_to_right_amount_of_cables` | LSmof, MSmof | The Functie is known and the count differs | `cable-amount-incorrect` (Functie, required, found) |
  | `eaardmof_connected_to_eaarddraad` | Eaardmof | No Eaarddraad touches it | `eaardmof-not-connected-to-eaarddraad` |

  See [localization-messages](../config/localization-messages.md) for the message catalog.

## How cables are counted

- An LSmof counts the LSkabels that touch it, an MSmof the MSkabels. Touching comes from the shared
  connectivity index; see
  [connectivity-index-and-geometry-caching](../decisions/connectivity-index-and-geometry-caching.md).
- A cable that runs through the mof counts once, the same as a cable that ends there. The count alone does not
  show whether the main cable is split at the mof (AFTAK SPLITSEND) or runs through it (AFTAK NIET SPLITSEND).
- A cable with Status VERWIJDERD is not counted, even when it touches the mof; see
  [verwijderd-objects-not-connected](../decisions/verwijderd-objects-not-connected.md). A VERWIJDERD mof in scope is still checked, and
  then has no connected cables.

## Unknown Functie

The config lists every Functie that the 12.1 XSD allows on an LSmof or MSmof. In practice,
`mof_required_amount_of_cables_unknown` therefore only fires when the Functie is missing or empty, which
[R.10](./R.10.md) also reports. When the Functie element is absent, the `{1}` placeholder of
`cable-amount-unknown` is not filled in.

## History

Until 2026-12-01, the Functie was first mapped to a category (Eind, Verbinding,
Faseovergang, Aftak) through a `MofFuncties` config group and `ma:map-mof-functie`. An aftak mof that touched
a BESTAAND cable then needed 2 cables, one of them NIEUW (`aftak_from_existing_cable_must_be_new_cable`).
That case was dropped: the catalog now lists AANSLUIT AFTAK and AFTAK NIET SPLITSEND, which need 2 cables
regardless of Status. The Eaardmof assert has its own message since the `cable-amount-incorrect` message
gained the Functie placeholder.

# Config dependency

The required number per Functie is the `MofFunctieVereisteVerbindingen` list in
`configuration/sys_config.xml`, read by `ma:required-connections-for-mof-functie`, which returns `-1` for a
Functie that is absent or not in the list; see [sys-config](../config/sys-config.md). The list is shared by
LSmof and MSmof. Only the XSD restricts which Functie values each mof type accepts.

# Tests

`v12.1/test/rule_validation_data/R.26/` has a passing and a failing fixture for every mof type and Functie the
XSD allows, named `<moftype>_<functie>.xml` (for example `lsmof_aftak_niet_splitsend.xml`), plus failing
`lsmof_no_function.xml` and `msmof_no_function.xml` and a passing and failing `eaardmof.xml`. The
`<moftype>_verbinding_verwijderd_kabel.xml` fixtures and failing `eaardmof_verwijderd_eaarddraad.xml` show that
VERWIJDERD cables and aarddraden are not counted. Each failing fixture produces exactly one assert. See [rule-test-fixtures](../testing/rule-test-fixtures.md).

Severity for this rule varies by scope; see [scope-severity-model](../domain/scope-severity-model.md) for the
scope × severity matrix.
