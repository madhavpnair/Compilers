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

(*ir -> mips goes here*)

let ir_to_mips (stmt : Ir.inst) : (string, Reg.t) Inst.t list =
  match stmt with
  | MoveI (t, n) ->
      (match get_loc t with
       | InReg rd -> [Inst.Addi (rd, Reg.Zero, n)]
       | Spilled label -> 
           [Inst.Addi (Reg.V1, Reg.Zero, n); Inst.Sw (Reg.V1, label)])

  | BinOp (res, t1, op, t2) ->
      let loc_res = get_loc res in
      let loc_1 = get_loc t1 in
      let loc_2 = get_loc t2 in

      (*Load t1 into $t8 if it's in memory*)
      let load1, r1 = match loc_1 with 
        | InReg r -> [], r 
        | Spilled l -> [Inst.Lw (Reg.T8, l)], Reg.T8 in
      
      (*similarly for t2*)
      let load2, r2 = match loc_2 with 
        | InReg r -> [], r 
        | Spilled l -> [Inst.Lw (Reg.T9, l)], Reg.T9 in

      (* $v1 for spilling result*)
      let target_reg = match loc_res with 
            | InReg r -> r 
            | Spilled _ -> Reg.V1 in

      let mips_op = match op with
        | Plus  -> Inst.Add (target_reg, r1, Reg r2)
        | Minus -> Inst.Sub (target_reg, r1, Reg r2)
        | Mul   -> Inst.Mul (target_reg, r1, Reg r2)
        | Div   -> Inst.Div (target_reg, r1, Reg r2) in

      let store_back = match loc_res with 
        | InReg _ -> [] 
        | Spilled l -> [Inst.Sw (Reg.V1, l)] in

      load1 @ load2 @ [mips_op] @ store_back

  | Print t ->
      let load, r = match get_loc t with 
        | InReg r -> [], r 
        | Spilled l -> [Inst.Lw (Reg.T8, l)], Reg.T8 in  (*using $t8*)
      load @ [Inst.Addi (Reg.V0, Reg.Zero, 1); Inst.Move (Reg.A0, r); Inst.Syscall]

  | _ -> []



let generate_data_section () =
  let last_used = temp_to_int (Temp.newTemp ()) - 1 in
  if last_used < 10 then ""
  else
    let rec build_labels id acc =
      if id > last_used then acc (*spilled enough*)
      else build_labels (id + 1) (acc ^ "temp_" ^ string_of_int id ^ ": .word 0\n")
    in
    ".data\n" ^ build_labels 10 ""


let compile (prog : Ast.stmt list) : string = 
  let rec ast_to_ir pgm st = 
    match pgm with
    | [] -> []
    | s :: rest -> 
        let insts, next_st = translate_stmt s st in 
        insts @ ast_to_ir rest next_st
  in
  let ir_list = ast_to_ir prog ST.empty in
  
  let data_sec = generate_data_section () in

  let mips_instrs = List.concat (List.map ir_to_mips ir_list) in

  let pr_reg = Reg.pretty in
  let body = List.map (fun i -> "  " ^ Inst.pretty pr_reg i) mips_instrs in
  
  data_sec ^ "\n.text\n.globl main\n\nmain:\n" ^ 
  (String.concat "\n" body) ^ 
  "\n  li $v0, 10\n  syscall" 
  
  (*li $v0, 10; syscall is exit syscall*)

