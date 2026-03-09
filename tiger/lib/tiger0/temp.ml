module type TEMP = sig
  type temp
  val newTemp : unit -> temp
  val tempToString : temp -> string

  type label
  val newlabel : unit -> label
  val labelToString : label -> string

end

module Temp : TEMP = struct
  type temp = int
  let nextTemp = ref 0
  let newTemp () =
    let t = !nextTemp in
    nextTemp := t + 1;
    t
  let tempToString t = "t" ^ string_of_int t

  type label = int
  let labCount = ref 0
  let newlabel () =
    let l = !labCount in
    labCount := l + 1;
    l
  let labelToString l = "L" ^ string_of_int l

end


