(* collate.sig — collation sort keys via Unicode normalization. *)

signature COLLATE =
sig
  val sortKey : string -> string
  val compare : string * string -> order
  val sort : string list -> string list
end
