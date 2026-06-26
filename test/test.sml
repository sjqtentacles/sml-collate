structure Tests =
struct
  open Harness
  structure C = Collate

  (* build a UTF-8 string from raw byte values *)
  fun bytes bs = String.implode (List.map Char.chr bs)

  (* accented words as UTF-8 byte sequences *)
  val resume_acc = bytes [0x72, 0xC3, 0xA9, 0x73, 0x75, 0x6D, 0xC3, 0xA9]  (* r-acute-sum-acute *)
  val resume_plain = "resume"
  val cafe_acc = bytes [0x63, 0x61, 0x66, 0xC3, 0xA9]  (* cafe-acute *)
  val cafe_plain = "cafe"
  val angstrom = bytes [0xC3, 0x85, 0x6E, 0x67, 0x73, 0x74, 0x72, 0x6F, 0x6D]  (* A-ring ngstrom *)

  fun ord2str LESS = "LESS" | ord2str EQUAL = "EQUAL" | ord2str GREATER = "GREATER"
  fun checkOrd name (e, a) = checkString name (ord2str e, ord2str a)

  fun run () =
  let
    val () = section "known sort orderings"
    val () = checkStringList "ascii order" (["a","b","c"], C.sort ["c","a","b"])
    val () = checkStringList "case fold sort" (["a","B"], C.sort ["B","a"])
    val () = checkString "sortKey stable" (C.sortKey "Hello", C.sortKey "Hello")

    val () = section "stripDiacritics"
    val () = checkString "resume_acc -> resume" ("resume", C.stripDiacritics resume_acc)
    val () = checkString "cafe_acc -> cafe" ("cafe", C.stripDiacritics cafe_acc)
    val () = checkString "ascii unchanged" ("hello", C.stripDiacritics "hello")

    val () = section "primaryKey ignores case and accents"
    val () = checkString "resume == resume_acc primary"
               (C.primaryKey resume_plain, C.primaryKey resume_acc)
    val () = checkString "cafe == cafe_acc primary"
               (C.primaryKey cafe_plain, C.primaryKey cafe_acc)
    val () = checkString "Resume == resume primary"
               (C.primaryKey "Resume", C.primaryKey "resume")

    val () = section "multi-level compare"
    val () = checkOrd "abc < abd" (LESS, C.compare ("abc", "abd"))
    (* accent breaks a primary tie: plain before accented *)
    val () = checkOrd "resume < resume_acc" (LESS, C.compare (resume_plain, resume_acc))
    val () = checkOrd "cafe < cafe_acc" (LESS, C.compare (cafe_plain, cafe_acc))
    (* case breaks a tie after accents *)
    val () = checkOrd "abc < Abc (case tertiary)" (LESS, C.compare ("abc", "Abc"))
    val () = checkOrd "identical equal" (EQUAL, C.compare ("hello", "hello"))

    val () = section "sort places accented near base"
    (* "cafe" should come right before the accented variant *)
    val sorted = C.sort [cafe_acc, "zoo", cafe_plain, "apple"]
    val () = checkStringList "linguistic order"
               (["apple", cafe_plain, cafe_acc, "zoo"], sorted)

    val () = section "sortBy"
    val pairs = [(3, "cherry"), (1, "apple"), (2, "Banana")]
    val () = checkIntList "sortBy snd -> apple,Banana,cherry"
               ([1,2,3], List.map #1 (C.sortBy #2 pairs))
  in Harness.run () end
end
