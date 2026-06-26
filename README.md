# sml-collate

[![CI](https://github.com/sjqtentacles/sml-collate/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-collate/actions/workflows/ci.yml)

Unicode-aware string collation for Standard ML. Generates sort keys that order
strings according to human linguistic expectations — accented letters near their
base letters, case-folded, with punctuation at appropriate positions — rather
than raw byte order.

## API

```sml
val sortKey         : string -> string          (* opaque binary key; String.compare matches `compare` *)
val primaryKey      : string -> string          (* base letters only (case- and accent-insensitive) *)
val stripDiacritics : string -> string          (* NFD then drop combining marks *)
val compare         : string * string -> order   (* multi-level: base, then accent, then case *)
val sort            : string list -> string list (* stable *)
val sortBy          : ('a -> string) -> 'a list -> 'a list
```

```sml
(* Diacritic-insensitive base form *)
Collate.stripDiacritics "résumé"     (* "resume" *)

(* Multi-level comparison: a primary tie is broken by accents, then by case *)
Collate.compare ("resume", "résumé")  (* LESS  — accent breaks the tie *)
Collate.compare ("abc", "Abc")        (* LESS  — lowercase before uppercase *)

(* Sort keys: String.compare on keys agrees with Collate.compare *)
val k1 = Collate.sortKey "résumé"
val k2 = Collate.sortKey "resume"
(* String.compare (k2, k1) = LESS *)

(* Sort a list of strings linguistically (accented variants near their base) *)
Collate.sort ["zoo", "café", "apple", "cafe"]
(* ["apple", "cafe", "café", "zoo"] *)

(* Sort records/tuples by a string projection *)
Collate.sortBy #2 [(3, "cherry"), (1, "apple"), (2, "Banana")]
(* [(1,"apple"), (2,"Banana"), (3,"cherry")] *)
```

## Algorithm

Multi-level comparison built on `sml-unicode`:

1. **Primary** — NFD-decompose, drop combining marks (U+0300..U+036F), and
   case-fold. Base letters only, so `resume`, `Resume`, and `résumé` tie here.
2. **Secondary** — NFD form with accents retained (case-folded), so a primary
   tie is broken by diacritics (plain before accented).
3. **Tertiary** — case, with lowercase ordered before uppercase.

`sortKey` packs the three levels into one binary string (separated by `\001`)
so `String.compare` on keys reproduces `compare`. Full CLDR locale tailoring is
not implemented.

## Known limitations

- **No locale tailoring**: uses a root-locale-style ordering. Swedish `ä/ö/å`
  sort near `a/o/a` here, not after `z` as Swedish rules require.
- Diacritic stripping covers the combining-marks block emitted by NFD over the
  Unicode subset shipped in `sml-unicode`; characters whose decompositions are
  not in that subset fall back to their own weights.
- Strings are expected to be valid UTF-8.

## Installing with smlpkg

```sh
smlpkg add github.com/sjqtentacles/sml-collate
smlpkg sync
```

Reference from your `.mlb`:

```
lib/github.com/sjqtentacles/sml-collate/collate.mlb
```

## Building and testing

```sh
make test        # MLton
make test-poly   # Poly/ML
make all-tests   # both
make clean
```

## Project layout

```
sml.pkg
Makefile
lib/github.com/sjqtentacles/sml-collate/
  collate.sig     COLLATE signature
  collate.sml     stripDiacritics + primary/secondary/tertiary keys + compare/sort
  collate.mlb
test/
  test.sml        stripDiacritics, multi-level compare, sort, sortBy
```

## License

MIT. See [LICENSE](LICENSE).
