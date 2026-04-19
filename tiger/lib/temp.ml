module type TEMP = sig
  type t
  val fresh : unit -> t
  val to_int : t -> int

  (*for pretty printing Can IR*)
  val to_string : t -> string

end

module Make () : TEMP = struct
  type t = int
  let nextTemp = ref 0
  let fresh () =
    let t = !nextTemp in
    nextTemp := t + 1;
    t
  let to_int t = t

  (*for pretty printing Can IR for testing*)
  let to_string t = string_of_int t

end

module Temp = Make ()
module Label = Make ()
