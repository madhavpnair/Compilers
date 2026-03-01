module type TEMP = sig
  type temp
  val newTemp : unit -> temp
  val tempToString : temp -> string
end

module Temp : TEMP = struct
  type temp = int
  let nextTemp = ref 0
  let newTemp () =
    let t = !nextTemp in
    nextTemp := t + 1;
    t
  let tempToString t = "t" ^ string_of_int t
end

