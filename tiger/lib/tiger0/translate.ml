open Ast
open Ir
open Temp
open Backend.Mips

(*symbol table*)
module ST = Map.Make(String)

(*ast -> ir goes here*)

(*Ast.binOp -> Ir.binOp*)
let map_binOp = function
  | Ast.Plus -> Ir.Plus | Ast.Minus -> Ir.Minus
  | Ast.Mul  -> Ir.Mul  | Ast.Div   -> Ir.Div

(*nested tree to flat list of ir inst*)
let rec translate_expr (e : Ast.expr) (st : Temp.temp ST.t) : (Temp.temp * Ir.inst list) =
  match e with
  | Const i ->
      let t = Temp.newTemp () in
      (t, [MoveI (t, i)]) 
  | Var name ->
      (match ST.find_opt name st with
       | Some t -> (t, [])
       | None -> failwith ("Undefined variable: " ^ name))
  | Op (e1, op, e2) ->
      let (t1, insts1) = translate_expr e1 st in
      let (t2, insts2) = translate_expr e2 st in
      let res = Temp.newTemp () in (*the result is stored in this temp reg*)
      let inst_for_op = BinOp (res, t1, map_binOp op, t2) in
      (res, insts1 @ insts2 @ [inst_for_op])

let translate_stmt (s : Ast.stmt) (st : Temp.temp ST.t) : (Ir.inst list * Temp.temp ST.t) =
  match s with
  | Assign (name, exp) ->
      let (t, insts) = translate_expr exp st in
      (insts @ [Store (name, t)], ST.add name t st) (*update the symbol table*)
  | Print exp ->
      let (t, insts) = translate_expr exp st in
      (insts @ [Print t], st)


(*couldn't find a better temp -> int w/o editing Temp module*)
external temp_to_int : Temp.temp -> int = "%identity"

type location = 
  | InReg of Reg.t 
  | Spilled of string

(*register allocation and spilling*)
let get_loc (t : Temp.temp) : location =
  let i = temp_to_int t in
  if i < 10 then 
    InReg (match i with
      | 0 -> Reg.T0 | 1 -> Reg.T1 | 2 -> Reg.T2 | 3 -> Reg.T3
      | 4 -> Reg.T4 | 5 -> Reg.T5 | 6 -> Reg.T6 | 7 -> Reg.T7
      | 8 -> Reg.T8 | 9 -> Reg.T9 (*should i reserve t8, t9?*)
      | _ -> failwith "Logic error")
  else 
    Spilled ("temp_" ^ string_of_int i)

