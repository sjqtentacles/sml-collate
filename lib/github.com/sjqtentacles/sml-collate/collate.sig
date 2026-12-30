(* collate.sig — multi-level Unicode collation. *)

signature COLLATE =
sig
  (* An opaque binary sort key. `String.compare` on two keys yields the same
     order as `compare` on the original strings. *)
  val sortKey : string -> string

  (* The primary (base-letter) key: case-folded and with diacritics stripped,
     so "resume", "Resume", and "resumé" share a primary key. *)
  val primaryKey : string -> string

  (* Strip combining diacritical marks (after canonical NFD decomposition),
     returning the de-accented UTF-8 string (case preserved). *)
  val stripDiacritics : string -> string

  (* Multi-level comparison: primary (base letters, case-insensitive,
     accent-insensitive) first, then a secondary level that distinguishes
     accents, then a tertiary level that distinguishes case (lowercase first).
     Canonically equivalent strings compare EQUAL. So
       "resume" < "résumé"   (accent breaks a primary tie)
       "abc"    < "abd"       (base letters differ at the primary level) *)
  val compare : string * string -> order

  (* Sort using `compare` (stable). *)
  val sort : string list -> string list

  (* Sort a list of values by a string projection (stable). *)
  val sortBy : ('a -> string) -> 'a list -> 'a list
end
