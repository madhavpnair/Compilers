open Ast
open Ir
open Temp
open Backend.Mips

(*symbol table*)
module ST = Map.Make(String)


(* ast -> IR *)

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


