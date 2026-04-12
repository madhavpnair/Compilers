open Ast
open Ir
open Temp
open Backend.Mips

(*symbol table*)
module ST = Map.Make(String)
type env_t = Temp.temp ST.t

(*ast -> ir goes here*)

(* Ast.binOp -> Ir.binOp *)
let map_binOp = function
  | Ast.Plus -> Ir.Plus | Ast.Minus -> Ir.Minus
  | Ast.Mul  -> Ir.Mul  | Ast.Div   -> Ir.Div


(*nested tree to flat list of ir inst*)
let rec translate_expr (e : Ast.expr) (st : env_t) : (Temp.temp * Ir.inst list) =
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
      let res = Temp.newTemp () in  (*the result is stored in this temp reg*)
      let inst_for_op = BinOp (res, t1, map_binOp op, t2) in
      (res, insts1 @ insts2 @ [inst_for_op])
  
let rec translate_stmt (s : Ast.stmt) (st : env_t) : (Ir.inst list * env_t) =
  match s with
  | Assign (name, exp) ->
      let (t, insts) = translate_expr exp st in
      (insts @ [Store (name, t)], ST.add name t st)  (*update the symbol table*)
  | Print exp ->
      let (t, insts) = translate_expr exp st in
      (insts @ [Print t], st)
      
  | For (loop_var_name, start_val, end_val, body) ->
      let t_i     = Temp.newTemp () in
      let t_stop  = Temp.newTemp () in
      let t_one   = Temp.newTemp () in  
      let l_start = Temp.newlabel () in
      let l_end   = Temp.newlabel () in

      let init_insts = [
        MoveI (t_i, start_val);
        MoveI (t_stop, end_val);
        MoveI (t_one, 1);                 (* incrementing by 1 only*)
        Label l_start;
        JumpIfGreater (t_i, t_stop, l_end)
      ] in

      (* the inner environment *)
      let etap = ST.add loop_var_name t_i st in

      let rec trans_block stmts env =
        match stmts with
        | [] -> []
        | s::ss -> 
            let insts, next_env = translate_stmt s env in
            insts @ trans_block ss next_env
      in
      let body_insts = trans_block body etap in

      let step_insts = [
        BinOp (t_i, t_i, Plus, t_one);
        Jump l_start;
        Label l_end
      ] in

    
      (init_insts @ body_insts @ step_insts, st) (*returns st - scope restored*)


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
      | 8 -> Reg.T8 | 9 -> Reg.T9 
      | _ -> failwith "Logic error")
  else 
    Spilled ("temp_" ^ string_of_int i)

let generate_data_section () =
  let last_used = temp_to_int (Temp.newTemp ()) - 1 in
  if last_used < 10 then ""
  else
    let rec build_labels id acc =
      if id > last_used then acc
      else build_labels (id + 1) (acc ^ "temp_" ^ string_of_int id ^ ": .word 0\n")
    in
    ".data\n" ^ build_labels 10 ""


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
      
      let load1, r1 = match get_loc t1 with 
        | InReg r -> [], r 
        | Spilled l -> [Inst.Lw (Reg.T8, l)], Reg.T8 in
      
      let load2, r2 = match get_loc t2 with 
        | InReg r -> [], r 
        | Spilled l -> [Inst.Lw (Reg.T9, l)], Reg.T9 in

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
        | Spilled l -> [Inst.Lw (Reg.T8, l)], Reg.T8 in 
      load @ [Inst.Addi (Reg.V0, Reg.Zero, 1); Inst.Move (Reg.A0, r); Inst.Syscall]

  | Label l -> 
      [Inst.Label (Temp.labelToString l)]
      
  | Jump l -> 
      [Inst.J (Temp.labelToString l)]
      
  | JumpIfGreater (t1, t2, l) ->
      let load1, r1 = match get_loc t1 with
        | InReg r -> [], r 
        | Spilled loc -> [Inst.Lw (Reg.T8, loc)], Reg.T8 in
      
      let load2, r2 = match get_loc t2 with 
        | InReg r -> [], r 
        | Spilled loc -> [Inst.Lw (Reg.T9, loc)], Reg.T9 in

      load1 @ load2 @ [Inst.Bgt (r1, Reg r2, Temp.labelToString l)]
      
  | _ -> []


(*this is the driver code*)

let compile (prog : Ast.stmt list) : string = 

  let rec ast_to_ir (pgm : Ast.stmt list) (st : env_t) = 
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
  let pr_instr = Inst.pretty in
  
  (*formatting the labels while printing mips assembly*)
  let match_instr i =  
    match i with 
      | Inst.Label _ -> pr_instr pr_reg i
      | _ -> "  " ^ pr_instr pr_reg i
  in
  let body = List.map match_instr mips_instrs in
  

  data_sec ^ "\n.text\n.globl main\n\nmain:\n" ^ 
  (String.concat "\n" body) ^ 
  "\n  li $v0, 10\n  syscall" 

(*li $v0, 10; syscall is exit syscall*)

