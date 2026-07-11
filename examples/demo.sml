(* demo.sml - multi-level Unicode collation: sort keys, diacritic
   stripping, primary-key case/accent folding, ordering, and stable
   sort/sortBy over literal strings. Deterministic: accented characters are
   given as explicit UTF-8 byte sequences (following test/test.sml's
   convention) so the source stays plain ASCII rather than depending on
   source-file text encoding. *)

structure C = Collate

(* build a UTF-8 string from raw byte values *)
fun bytes bs = String.implode (List.map Char.chr bs)

val resume_acc = bytes [0x72, 0xC3, 0xA9, 0x73, 0x75, 0x6D, 0xC3, 0xA9]  (* r-acute-s-u-m-acute *)
val resume_plain = "resume"
val cafe_acc = bytes [0x63, 0x61, 0x66, 0xC3, 0xA9]  (* c-a-f-acute *)

fun ord2str LESS = "LESS" | ord2str EQUAL = "EQUAL" | ord2str GREATER = "GREATER"

val () = print "stripDiacritics:\n"
val () = print ("  stripDiacritics resume_acc = " ^ C.stripDiacritics resume_acc ^ "\n")
val () = print ("  stripDiacritics cafe_acc   = " ^ C.stripDiacritics cafe_acc ^ "\n")

val () = print "\nprimaryKey folds case and accents:\n"
val () = print ("  primaryKey \"resume\"  = " ^ C.primaryKey resume_plain ^ "\n")
val () = print ("  primaryKey resume_acc = " ^ C.primaryKey resume_acc ^ "\n")
val () = print ("  primaryKey \"resume\" = primaryKey resume_acc?     = "
                ^ Bool.toString (C.primaryKey resume_plain = C.primaryKey resume_acc)
                ^ "\n")
val () = print ("  primaryKey \"Resume\" = primaryKey \"resume\"? = "
                ^ Bool.toString (C.primaryKey "Resume" = C.primaryKey "resume")
                ^ "\n")

val () = print "\nsortKey: String.compare on keys matches compare on the strings:\n"
val () = print ("  sortKey order(resume, resume_acc) matches compare? = "
                ^ Bool.toString
                    (String.compare (C.sortKey resume_plain, C.sortKey resume_acc)
                     = C.compare (resume_plain, resume_acc))
                ^ "\n")

val () = print "\ncompare: accent breaks a primary tie, case breaks a tie after that:\n"
val () = print ("  compare (resume, resume_acc) = "
                ^ ord2str (C.compare (resume_plain, resume_acc)) ^ "\n")
val () = print ("  compare (abc, Abd)            = "
                ^ ord2str (C.compare ("abc", "Abd")) ^ "\n")
val () = print ("  compare (abc, Abc)            = "
                ^ ord2str (C.compare ("abc", "Abc")) ^ "\n")

val () = print "\nsort (stable, multi-level):\n"
val words = [cafe_acc, "zoo", "cafe", "apple", resume_acc, resume_plain]
val sorted = C.sort words
val () = print ("  input  = [" ^ String.concatWith ", " words ^ "]\n")
val () = print ("  sorted = [" ^ String.concatWith ", " sorted ^ "]\n")

val () = print "\nsortBy on a name/age projection:\n"
val people = [("Bob", 30), ("alice", 25), ("Amy", 40)]
val byName = C.sortBy #1 people
val () = print ("  sortBy #1 = ["
                ^ String.concatWith ", "
                    (List.map (fn (n, a) => n ^ ":" ^ Int.toString a) byName)
                ^ "]\n")
