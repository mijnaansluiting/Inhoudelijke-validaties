# Decisions

Tacit "why" behind past changes, recovered from git/PR history — not
otherwise derivable from reading the code alone.

* [Bestand-category rules are severity-scopeless](./scope-bound-vs-scopeless-rules.md) - Why file-level rules like R.1/R.2/R.35/R.40 always report severity "Fout" instead of being matched against a scope.
* [Rounding geometric comparisons to millimeters](./distance-precision-rounding.md) - Why distance/touch checks round to a configured decimal precision instead of comparing raw floating-point doubles.
* [Shared connectivity index and geometry caching](./connectivity-index-and-geometry-caching.md) - Why R.20, R.22, R.23, R.25, R.26, and R.39 now share one precomputed touch index instead of each doing its own brute-force geometry scan.
* [Objects with Status VERWIJDERD don't count as connected](./verwijderd-objects-not-connected.md) - Why a removed object that still touches a cable, mof or station is ignored by R.20–R.23, R.25, R.26 and R.39, while those rules still check the removed object itself.
* [Memoized geometry parsing](./geometry-parse-caching.md) - Why parsing a geometry's raw GML coordinate string is now cached per node, and why R.21 was the dominant remaining cost the connectivity-index fix didn't touch.
* [Multiversion model](./multiversion-model.md) - What a version (an NLCS++ version) is, how versions share/override patterns, config, catalog and test data, and how a version is selected at validation time.
* [Coord-node coordinate representation costs ~34% vs. array(xs:double)](./coord-representation-array-vs-node.md) - Benchmark finding that representing parsed coordinates as `Coord` XML element nodes is measurably slower than a flat array-of-doubles representation, independent of caching; not yet acted on.
* [Use idiv where an integer is needed](./integer-division-idiv.md) - Why a division that feeds a `to` range uses `idiv`: Saxon for Java returns an integer from an exact `div`, SaxonJS follows the spec and returns a decimal, which broke R.36 in the Node.js example.
