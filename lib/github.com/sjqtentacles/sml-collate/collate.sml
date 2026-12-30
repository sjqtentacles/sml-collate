structure Collate :> COLLATE =
struct
  (* Unicode combining diacritical marks (the main block); these are the
     codepoints NFD emits after a base letter. *)
  fun isCombining cp = cp >= 0x300 andalso cp <= 0x36F

  fun nfd cps = Unicode.normalize Unicode.NFD cps

  fun stripDiacritics s =
    let val cps = nfd (Unicode.decodeUtf8 s)
        val base = List.filter (fn cp => not (isCombining cp)) cps
    in Unicode.encodeUtf8 base end

  (* lowercase ASCII first (cheap), then Unicode case-fold for the rest *)
  fun fold cps = Unicode.caseFold cps

  (* primary: base letters only, case- and accent-insensitive *)
  fun primaryKey s =
    let val lowered = String.map Char.toLower s
        val cps = nfd (Unicode.decodeUtf8 lowered)
        val base = List.filter (fn cp => not (isCombining cp)) cps
    in Unicode.encodeUtf8 (fold base) end

  (* secondary: accents only. Every base character becomes the same low byte,
     so a combining mark always sorts after "no mark here", whatever character
     follows in the other string. *)
  fun secondaryKey s =
    String.concat
      (List.map (fn cp => if isCombining cp then Unicode.encodeUtf8 [cp] else "\002")
                (nfd (Unicode.decodeUtf8 s)))

  (* tertiary: one case flag per base character, lowercase before uppercase, so
     "abc" < "Abc". Final sigma folds to sigma but is itself lowercase; its own
     flag keeps it distinct from capital sigma. *)
  fun tertiaryKey s =
    let fun flag cp = if cp = 0x3C2 then #"\003"
                      else if fold [cp] <> [cp] then #"\004"
                      else #"\002"
        val base = List.filter (fn cp => not (isCombining cp))
                               (nfd (Unicode.decodeUtf8 s))
    in String.implode (List.map flag base) end

  (* A single binary key whose String.compare matches `compare`'s three levels.
     \000 separates the levels; \000 and \001 inside the primary key are escaped,
     keeping their order (the other two keys never contain them). *)
  fun sortKey s =
    let fun escape #"\000" = "\001\001"
          | escape #"\001" = "\001\002"
          | escape c = String.str c
    in String.concatWith "\000"
         [String.translate escape (primaryKey s), secondaryKey s, tertiaryKey s]
    end

  fun compare (a, b) =
    case String.compare (primaryKey a, primaryKey b) of
        EQUAL =>
          (case String.compare (secondaryKey a, secondaryKey b) of
               EQUAL => String.compare (tertiaryKey a, tertiaryKey b)
             | ord => ord)
      | ord => ord

  (* stable insertion sort *)
  fun sortBy keyOf xs =
    let fun ins (x, []) = [x]
          | ins (x, y :: ys) =
              if compare (keyOf x, keyOf y) = GREATER then y :: ins (x, ys)
              else x :: y :: ys
    in List.foldr ins [] xs end

  fun sort xs = sortBy (fn s => s) xs
end
