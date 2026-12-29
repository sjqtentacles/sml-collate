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
2. **Secondary** — the combining marks of the NFD form and their positions, so a
   primary tie is broken by diacritics (plain before accented).
3. **Tertiary** — case of each base character, with lowercase ordered before
   uppercase.

Canonically equivalent strings (precomposed `é` and `e` + U+0301) compare
`EQUAL`. `sortKey` packs the three levels into one binary string (separated by
`\000`, with `\000` and `\001` in the text escaped) so `String.compare` on keys reproduces `compare`. Full CLDR locale tailoring is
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

## Example

`make example` builds and runs [`examples/demo.sml`](examples/demo.sml), which
exercises `stripDiacritics`, `primaryKey`, `sortKey`, `compare`, `sort`, and
`sortBy` over literal strings with accents (given as explicit UTF-8 byte
sequences, so the demo source itself stays plain ASCII) (output is
byte-identical under MLton and Poly/ML):

```
stripDiacritics:
  stripDiacritics resume_acc = resume
  stripDiacritics cafe_acc   = cafe

primaryKey folds case and accents:
  primaryKey "resume"  = resume
  primaryKey resume_acc = resume
  primaryKey "resume" = primaryKey resume_acc?     = true
  primaryKey "Resume" = primaryKey "resume"? = true

sortKey: String.compare on keys matches compare on the strings:
  sortKey order(resume, resume_acc) matches compare? = true

compare: accent breaks a primary tie, case breaks a tie after that:
  compare (resume, resume_acc) = LESS
  compare (abc, Abd)            = LESS
  compare (abc, Abc)            = LESS

sort (stable, multi-level):
  input  = [café, zoo, cafe, apple, résumé, resume]
  sorted = [apple, cafe, café, resume, résumé, zoo]

sortBy on a name/age projection:
  sortBy #1 = [alice:25, Amy:40, Bob:30]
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
