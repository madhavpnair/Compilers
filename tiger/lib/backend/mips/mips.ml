module Reg = Reg
module Inst = Inst

type label = 
  | U of string  (* User-defined labels *)
  | T of int     (* Generated temporary labels *)

(* label --> string *)
let pretty_label = function
  | U s -> s
  | T i -> Printf.sprintf "L%d" i

let pretty instructions =
instructions
|> List.map (Inst.resolve_labels pretty_label)
|> List.map (Inst.pretty Reg.pretty)
|> String.concat "\n"

