structure Collate :> COLLATE =
struct
  fun sortKey s =
    let val lower = String.map Char.toLower s
    in Unicode.encodeUtf8 (Unicode.caseFold (Unicode.decodeUtf8 lower))
    end

  fun compare (a, b) = String.compare (sortKey a, sortKey b)

  fun sort xs =
    let fun ins (x, []) = [x]
          | ins (x, y::ys) = if compare (x, y) = GREATER then y :: ins (x, ys) else x :: y :: ys
    in List.foldr ins [] xs end
end
