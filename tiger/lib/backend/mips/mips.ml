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

(*
  (label,Reg.t)Inst.t -> (string,Reg.t)Inst.t -> string
  we exploit the fact that Inst.t is polymorphic type ('l,'r)

  first step is done by Inst.resolve_labels function with the help of pretty_label function
  final step is done by Inst.pretty function with the help of Reg.pretty function
  
*)