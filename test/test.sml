structure Tests =
struct
  open Harness
  structure C = Collate
  fun run () =
  let
    val () = section "known sort orderings"
    val () = checkStringList "ascii order" (["a","b","c"], C.sort ["c","a","b"])
    val () = checkStringList "case fold sort" (["a","B"], C.sort ["B","a"])
    val () = checkString "sortKey stable" (C.sortKey "Hello", C.sortKey "Hello")
  in Harness.run () end
end
