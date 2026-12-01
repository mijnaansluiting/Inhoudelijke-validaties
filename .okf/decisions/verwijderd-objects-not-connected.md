---
type: Decision
title: Objects with Status VERWIJDERD don't count as connected
description: Why a removed object that still touches a cable, mof or station is ignored by the connectivity rules R.20–R.23, R.25, R.26 and R.39, while those rules still check the removed object itself.
tags: decision, geometry, connectivity
generated:
  by: claude-code/opus-5-5
  at: "2026-12-01T12:02:44Z"
sources:
  - resource: "https://github.com/mijnaansluiting/Inhoudelijke-validaties/commit/e5d28afc5f1d15fa443c8d5d2fd3d8165bbd64bc"
    title: "e5d28af — Skip objects with Status VERWIJDERD when checking for connected geometries"
  - resource: "../../v12.1/xsl_functions/connectivity_functions.xsl"
    title: "connectivity_functions.xsl"
  - resource: "../../v12.1/xsl_functions/helper_functions.xsl"
    title: "helper_functions.xsl (ma:is-verwijderd)"
  - resource: "../../v12.1/rules/abstract_patterns/topologie/geldig_eindpunt_kabel.sch"
    title: "geldig_eindpunt_kabel.sch (R.21)"
  - resource: "https://github.com/mijnaansluiting/Inhoudelijke-validaties/commit/8c9fa10544e6c922d586253da94e611c589f148a"
    title: "8c9fa10 — Add VERWIJDERD exception explicitly to the docs"
  - resource: "../../v12.1/doc/NLCSValidatieRegels.xml"
    title: "NLCS Validatieregels catalog (toelichting of R.20–R.23, R.25, R.26, R.39)"
---

# Context

An NLCS++ file can contain an object with Status VERWIJDERD that still touches a NIEUW or REVISIE object.
For example, when a cable section is replaced in an Eindrevisie, the removed section can still end at the new
mof. The connectivity rules found connections purely by geometry, whatever the Status, so the removed object
counted as connected. In that example, [R.26](../rules/R.26.md) reported a VERBINDING mof with 3 cables (2
required) as a Fout.

# Decision

A VERWIJDERD object is removed: it is not used for connectivity calculations, even when its geometry still
touches another object.

- `ma:is-verwijderd($object)` in `helper_functions.xsl` tells whether an object has Status VERWIJDERD.
- The shared connectivity index in `connectivity_functions.xsl` leaves VERWIJDERD objects out of both its point
  and line populations; see [connectivity-index-and-geometry-caching](./connectivity-index-and-geometry-caching.md).
  `ma:touching-kabels`, `ma:touching-moffen` and `ma:touching-kabels-via-moffen` therefore never return one,
  and return nothing when given one. This covers [R.20](../rules/R.20.md), [R.22](../rules/R.22.md),
  [R.23](../rules/R.23.md), [R.25](../rules/R.25.md), [R.26](../rules/R.26.md) and [R.39](../rules/R.39.md).
- [R.21](../rules/R.21.md) doesn't use the index, so its end-point lookups (moffen, overdrachtspunten,
  aardpennen, stations, kasten) filter out VERWIJDERD objects themselves. The project area lookup is
  unchanged.

# Documentation

The [rule catalog](../architecture/rule-catalog.md) states this in the `toelichting` of each of the seven
rules, in Dutch and phrased for that rule, e.g. for R.26: "Kabels en Eaarddraden met Status VERWIJDERD worden
overgeslagen, ook als hun geometrie de mof raakt: ze tellen niet mee voor het aantal verbonden kabels." R.23
already had a `toelichting`, so the sentence is appended to it. The generated `NLCSValidatieRegels.html` shows
the same text.

# Removed objects are still checked themselves

The rules only ignore a VERWIJDERD object as a connection partner. When a VERWIJDERD object is in scope, the
rules still check it, and because nothing counts as connected to it, a connectivity check on it fails.
Skipping VERWIJDERD objects as rule context was considered and rejected:

- Scope "Definitief Ontwerp" lists Status VERWIJDERD and evaluates R.20, and the
  [scope coverage tests](../testing/scope-coverage-tests.md) require every rule of a scope to fire for each
  of its Status × Bedrijfstoestand combinations. Skipping the context would make R.20 go missing there.
- In valid data the case doesn't occur. A VERWIJDERD object must have Bedrijfstoestand GEEN
  ([R.42](../rules/R.42.md)), and no scope lists GEEN, so a valid VERWIJDERD object is never in scope for these
  rules; see [scope-severity-model](../domain/scope-severity-model.md). A VERWIJDERD object with another
  Bedrijfstoestand is already a Fout under R.42.

# Tests

Each affected rule has fixtures with a VERWIJDERD object that would change the outcome if it still counted;
see [rule-test-fixtures](../testing/rule-test-fixtures.md). Their names contain `verwijderd`, for example
`R.20/failing/lsmof_connected_to_verwijderd_lskabel.xml` (a mof that only touches a removed cable is not
connected) and `R.26/passing/lsmof_verbinding_verwijderd_kabel.xml` (a removed third cable is not counted).
Without the change, exactly these 17 fixtures fail.
