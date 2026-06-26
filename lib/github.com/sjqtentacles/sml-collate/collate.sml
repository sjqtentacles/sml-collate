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

  (* secondary: keep accents (distinguishes café from cafe), but fold case *)
  fun secondaryKey s =
    let val lowered = String.map Char.toLower s
        val cps = nfd (Unicode.decodeUtf8 lowered)
    in Unicode.encodeUtf8 (fold cps) end

  (* tertiary: distinguish case with lowercase sorting before uppercase. We emit,
     per character, the lowercased byte followed by a case flag (0 = lower/other,
     1 = upper), so "abc" < "Abc". *)
  fun tertiaryKey s =
    String.concat
      (List.map (fn c =>
        let val lc = Char.toLower c
            val flag = if Char.isUpper c then #"\001" else #"\000"
        in String.implode [lc, flag] end)
       (String.explode s))

  (* A single binary key whose String.compare matches `compare`'s three levels,
     using \001 as a level separator that cannot appear in normal text keys. *)
  fun sortKey s =
    String.concatWith "\001" [primaryKey s, secondaryKey s, tertiaryKey s]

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
