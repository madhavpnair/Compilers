module type TEMP = sig
  type t
  val fresh : unit -> t
  val to_int : t -> int

end

module Make () : TEMP = struct
  type t = int
  let nextTemp = ref 0
  let fresh () =
    let t = !nextTemp in
    nextTemp := t + 1;
    t
  let to_int t = t

end

module Temp = Make ()
module Label = Make ()