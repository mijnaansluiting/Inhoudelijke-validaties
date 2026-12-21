---
type: Decision
title: Use idiv where an integer is needed
description: Why the XSL function libraries use idiv, not div, when a division feeds a range or another integer-only spot, so the rules also run in SaxonJS and not only in Saxon for Java.
tags: decision, xslt, portability, geometry
generated:
  by: claude-code/opus-5-5
  at: "2026-12-02T12:56:21Z"
sources:
  - id: geometry-functions
    resource: "../../v12.1/xsl_functions/geometry_functions.xsl"
    title: "geometry_functions.xsl"
  - id: xpath-numeric-divide
    resource: "https://www.w3.org/TR/xpath-functions-31/#func-numeric-divide"
    title: "XPath and XQuery Functions and Operators 3.1: op:numeric-divide"
  - id: xpath-range
    resource: "https://www.w3.org/TR/xpath-31/#id-range-expressions"
    title: "XPath 3.1: Range Expressions"
  - id: examples-repo
    resource: "https://github.com/krn-sytse/Inhoudelijke-validaties-examples"
    title: "Inhoudelijke-validaties-examples (Java, Python and Node.js examples)"
---

# Context

The release zip ([build-and-release](../architecture/build-and-release.md))
is meant to run with any Saxon. The examples repository runs it with
Saxon-HE for Java, saxonche (SaxonC) in Python and saxonjs-he in Node.js.[^examples-repo]
With release v2026.1 the Node.js example failed on both sample files,
including the one that should pass:

```
err:XPTY0004 Required item type of second operand of 'to' is xs:integer;
supplied value is xs:decimal('2')
```

SaxonJS reported it at `main_scope_checks.xsl#175`, the line of the compiled
schema that holds the rule templates. The expression itself was in
`ma:buffer-line` in `geometry_functions.xsl`:[^geometry-functions]

```xml
<for-each select="1 to count($left_bounds_segments) div 2">
<for-each select="1 to count($right_bounds_in_segments) div 2">
```

`ma:buffer-line` is called by `ma:line-within-range-of-line`. Three rules
use that function:

- [R.36](../rules/R.36.md), for every mantelbuis with content.
- [R.43](../rules/R.43.md), when a file has an Aaanlegtechniek and a cable,
  mantelbuis or aarddraad.
- R.4-A ([R.4](../rules/R.4.md)), under the same condition as R.43.

The sample files have a mantelbuis around a cable, so R.36 reached it.

# Cause

In XPath, `div` on two `xs:integer` values returns an `xs:decimal`,[^xpath-numeric-divide]
and both operands of `to` must be `xs:integer`. A decimal is not converted,
so `1 to 4 div 2` is a type error.[^xpath-range]

SaxonJS follows the spec. Saxon for Java returns an `xs:integer` when the
division has no remainder, and saxonche behaves the same. Tested on
2026-12-02:

| Expression | Saxon-HE 12.8 (Java) | SaxonJS 3.0.0-beta2 |
|---|---|---|
| `(4 div 2) instance of xs:integer` | `true` | `false` |
| `1 to count(...) div 2`, count of 4 | `1 2` | `XPTY0004` |

Every kept segment adds exactly two bounds, so the count is always even and
the division always exact. Saxon for Java therefore never hit the error, and
CI only runs Saxon for Java (see [workflows](../ci/workflows.md)).

# Decision

Both expressions now use `idiv`, which returns an `xs:integer`, as
`helper_functions.xsl` already did when splitting coordinate strings into
pairs and triples. The count is always even, so results don't change.

Checked on 2026-12-02 by running the rule fixtures through Saxon-HE 12.8 and
through SaxonJS 3.0.0-beta2. For SaxonJS, each compiled rule was turned into
SEF with xslt3-he:

| Fixtures | Saxon for Java | SaxonJS, before | SaxonJS, after |
|---|---|---|---|
| R.36 (12) | all pass | all 12 crash | all pass |
| R.43 (15) | all pass | 12 crash | all pass |
| R.4 (21) | all pass | all pass | all pass |

The three R.43 fixtures that did not crash contain only an Aaanlegtechniek.
None of the R.4 fixtures has an Aaanlegtechniek, so R.4-A never reached
`ma:buffer-line`. The fixed release also gives the Node.js example the same
failed asserts as Java: none for the examples' `passing.xml` and the same
four for `failing.xml`. The existing fixtures would catch a mistake like this
if CI also ran them in SaxonJS.

# Why this matters

Use `idiv`, or wrap the result in `xs:integer(...)`, wherever a division
feeds something that needs an integer: a `to` range, or a parameter or
variable typed `xs:integer`. Don't count on Saxon for Java to hand back an
integer from `div`. Plain `div` on doubles (distances, angles,
`ma:trim-decimals`) is fine. Because Saxon for Java accepts this mistake, a
green CI run does not show that the rules work in SaxonJS.

[^examples-repo]: The `java/`, `python/` and `node/` examples; the Node.js one
    compiles `main_scope_checks.xsl` to SEF with xslt3-he.
[^geometry-functions]: `ma:buffer-line`, lines 386 and 408 before the fix.
[^xpath-numeric-divide]: "As a special case, if the types of both `$arg1` and
    `$arg2` are `xs:integer`, then the return type is `xs:decimal`."
[^xpath-range]: Each operand of `to` is converted as if it were a function
    argument with expected type `xs:integer?`.
