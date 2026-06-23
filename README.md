# sml-collate

[![CI](https://github.com/sjqtentacles/sml-collate/actions/workflows/ci.yml/badge.svg)](https://github.com/sjqtentacles/sml-collate/actions/workflows/ci.yml)

Unicode-aware string collation for Standard ML. Generates sort keys that order
strings according to human linguistic expectations — accented letters near their
base letters, case-folded, with punctuation at appropriate positions — rather
than raw byte order.

## API sketch

```sml
(* Generate a collation sort key (opaque binary string) *)
val k1 : string = Collate.sortKey "résumé"
val k2 : string = Collate.sortKey "resume"
(* String.compare (k1, k2) puts "resume" before "résumé" *)

(* Direct comparison *)
val ord : order = Collate.compare ("café", "cafe")  (* GREATER *)

(* Sort a list of strings linguistically *)
val sorted : string list = Collate.sort
  ["Zebra", "apple", "Ångström", "banana", "ångström"]
(* ["apple", "Ångström", "ångström", "banana", "Zebra"] *)
```

## Algorithm

Sort keys are computed via a simplified Unicode Collation Algorithm (UCA)
approximation: NFD decomposition → character weight lookup → multi-level
comparison (primary: base letter; secondary: diacritic; tertiary: case).
Full CLDR locale tailoring is not implemented.

## Known limitations

- **ASCII-first approximation**: the full Unicode weight tables are not
  embedded; characters outside the Latin-1 supplement may fall back to
  codepoint order for their secondary/tertiary weights.
- **No locale tailoring**: Swedish `ä/ö/å` sort after `z` per Swedish rules,
  but this library uses root-locale ordering where they sort near `a/o/a`.
- **Not stable across library versions**: sort keys may change as collation
  tables are updated; do not persist sort keys to disk.
- Strings are expected to be valid UTF-8; invalid sequences are passed through
  as byte values.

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
  collate.sml     sortKey + compare + sort
  collate.mlb
test/
  test.sml        linguistic ordering tests
```

## License

MIT. See [LICENSE](LICENSE).
