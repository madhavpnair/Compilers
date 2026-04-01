
(* for interpreter*)
(* let plus  e1 e2 = Op (e1, Plus, e2)
let minus e1 e2 = Op (e1, Minus, e2)
let mul e1 e2 = Op (e1, Mul, e2)
let div e1 e2 = Op (e1, Div, e2)

let binOpDenote = function
  | Plus -> Int.add
  | Minus -> Int.sub
  | Mul -> Int.mul
  | Div -> Int.div *)

(* from /tiger/lib/backend/mips/inst.ml ----------------------------------------------------------*)
(* hierarchial approach for inst types*)

(* type 'r arithmetic =
  | Abs 'r * 'r
  | Add 'r * 'r * 'r
  | Addi 'r * 'r * int
  | Addu 'r * 'r * 'r
  | Addui 'r * 'r * int 
  | And 'r * 'r * 'r
  | Andi 'r * 'r * int  
  | Div 'r * 'r 
  | Divu 'r * 'r
  | Mul 'r * 'r
  | Sub 'r * 'r * 'r
  | Subi 'r * 'r * int
  | Neg of 'r * 'r

type logic = 
 
  | Nor of 'r * 'r * 'r
  | Or  of 'r * 'r * 'r
  | Ori of 'r * 'r * int
  | Ror of 'r * 'r * 'r
  | Rol of 'r * 'r * 'r
  | Xor of 'r * 'r * 'r
  | Sll of 'r * 'r * int
  | Srl of 'r * 'r * int


type load =
  | La of 'r * int  
  | Lb of 'r * int
  | Lbu of 'r * int
  | Lh of 'r * int
  | Lhu of 'r * int
  | Lw of 'r * int

type store =
  | Sb of 'r * int
  | Sh of 'r * int
  | Sw of 'r * int


type inst =
  | ArithR of arithmetic 'r * 'r * 'r
  | ArithI of arithmetic 'r * 'r * int
  | Logic
  | ConstManipulate
  | Compare
  | Branch
  | Jump
  | Load
  | Store
  | DataMove
 *)

 (*translate.ml*)

 (*ir to mips*)

(*to satisfy temp type*)
let zero  = Temp.newTemp ()
let v0= Temp.newTemp ()
let a0 = Temp.newTemp ()

let ir_to_mips_inst (ir_instr : Ir.inst) : (string, Temp.temp) Inst.t list =
  match ir_instr with
  | MoveI (t, i) -> [Inst.Addi (t, zero, i)]
  | Move (t1, t2) -> [Inst.Move (t1, t2)]
  | BinOp (d, l, Plus, r)  -> [Inst.Add (d, l, Reg r)]
  | BinOp (d, l, Minus, r) -> [Inst.Sub (d, l, Reg r)]
  | BinOp (d, l, Mul, r)   -> [Inst.Mul (d, l, Reg r)]
  | BinOp (d, l, Div, r)   -> [Inst.Div (d, l, Reg r)]
  | Print t -> 
      [ Inst.Addi (v0, zero, 1); 
        Inst.Move (a0, t); 
        Inst.Syscall ] 
  | _ -> [] 

(* ============================================================
   PART 3: TRANSLATE PIPELINE
   ============================================================ *)

let mips_temps = [| "$t0"; "$t1"; "$t2"; "$t3"; "$t4"; "$t5"; "$t6"; "$t7"; "$t8"; "$t9" |]

let translate (program : Ast.prog) : string =
  let rec ast_to_ir pgm st acc =
    match pgm with
    | [] -> acc
    | s :: rest -> 
        let (insts, next_st) = translate_stmt s st in
        ast_to_ir rest next_st (acc @ insts)
  in
  let ir_list = ast_to_ir program ST.empty [] in
  let mips_insts = List.concat (List.map ir_to_mips_inst ir_list) in

  (* Greedy Register Allocation Mapping *)
  let allocation = Hashtbl.create 10 in
  let next_reg = ref 0 in

  (* Pre-map our special generated registers *)
  Hashtbl.add allocation zero  "$zero";
  Hashtbl.add allocation v0"$v0";
  Hashtbl.add allocation a0 "$a0";

  let get_reg_name (t : Temp.temp) : string =
    match Hashtbl.find_opt allocation t with
    | Some r -> r
    | None ->
        if !next_reg >= 10 then failwith "Register Spill Error: Out of $t0-$t9"
        else
          let r = mips_temps.(!next_reg) in
          Hashtbl.add allocation t r;
          incr next_reg;
          r
  in

  (* Use Backend.Inst.pretty *)
  let formatted_code = List.map (fun inst -> 
    match inst with
    | Inst.Syscall  -> "  syscall" (* Qualify Label with Inst *)
    | _ -> "  " ^ (Inst.pretty get_reg_name inst)
  ) mips_insts in

  ".text\n.globl main\n\nmain:\n" ^ 
  (String.concat "\n" formatted_code) ^ 
  "\n  li $v0, 10\n  syscall"



open Backend.Mips
open Ast
open Ir
open Temp

let rec trans_expr (e : expr) : Temp.temp * ir_stmt list =
  match e with
  | Const n -> 
      let t = Temp.newtemp() in
      (t,[LoadConst(t,n)])
  | Var x ->
      let t = Temp.newtemp() in
      (t,[LoadVar(t,x)])
  | Op(e1,op,e2) -> 
      let (t1,ir_stmt1) = trans_expr e1 in
      let (t2,ir_stmt2) = trans_expr e2 in
      let t = Temp.newtemp() in 
      (t,ir_stmt1 @ ir_stmt2 @ [BinOp(t,t1,op,t2)])

let trans_stmt (s : stmt) : ir_stmt list = 
  match s with 
  | Assign(x,e) ->
      let (t,ir_stmt) = trans_expr e in
      (ir_stmt @ [StoreVar(x,t)])
  | Print e ->
    let (t,ir_stmt) = trans_expr e in
    (ir_stmt @ [PrintInt t])

let reg_alloc (t : Temp.temp) : Reg.reg = 
  match t with
  | 0 -> Reg.T0 | 1 -> Reg.T1 | 2 -> Reg.T2 | 3 -> Reg.T3
  | 4 -> Reg.T4 | 5 -> Reg.T5 | 6 -> Reg.T6 | 7 -> Reg.T7
  | 8 -> Reg.T8 | 9 -> Reg.T9
  | _ -> failwith "Ran out of MIPS Registers"

let ir_to_mips (stmt : ir_stmt) : (string, Reg.reg) Inst.inst list = 
  match stmt with
  | LoadConst(t,n) ->
      let rd = reg_alloc t in
      [Inst.Arith(Inst.Addi(rd,Reg.Zero,n))]
  | LoadVar(t,x) ->
      let rd = reg_alloc t in
      [Inst.Load(Inst.Lw(rd, Inst.Label x))]    
  | StoreVar(x,t) ->
      let rs = reg_alloc t in
      [Inst.Store(Inst.Sw(rs, Inst.Label x))]  
  | BinOp(t,t1,op,t2) ->
      let rd = reg_alloc t in
      let rs = reg_alloc t1 in
      let rt = reg_alloc t2 in
      (match op with
      | Plus -> [Inst.Arith(Inst.Add(rd,rs,rt))]
      | Minus -> [Inst.Arith(Inst.Sub(rd,rs,rt))]
      | Mul -> [Inst.Arith(Inst.Mul(rd,rs,rt))]
      | Div -> [Inst.Arith(Inst.Div(rs,rt))]
        )
  | PrintInt src ->
      let rs = reg_alloc src in
      [ Inst.Arith (Inst.Addi (Reg.V0, Reg.Zero, 1)); 
        Inst.Arith (Inst.Add (Reg.A0, rs, Reg.Zero)); 
        Inst.Syscall ]

let compile (prog : program) : (string, Reg.reg) Inst.inst list =
  let ir_stmts = List.concat(List.map trans_stmt prog) in
  List.concat(List.map ir_to_mips ir_stmts)


(* --------------------------------------------- *)

(* compatible with the previous code, but more modular and structured. The translation pipeline is clearer, and the register allocation is separated from the IR to MIPS mapping. *)


  (* --- 1. Register Allocation --- *)
(* Cast abstract temp to int for the match statement *)
external temp_to_int : Temp.temp -> int = "%identity"

let reg_alloc (t : Temp.temp) : Reg.t = 
  match temp_to_int t with
  | 0 -> Reg.T0 | 1 -> Reg.T1 | 2 -> Reg.T2 | 3 -> Reg.T3
  | 4 -> Reg.T4 | 5 -> Reg.T5 | 6 -> Reg.T6 | 7 -> Reg.T7
  | 8 -> Reg.T8 | 9 -> Reg.T9
  | _ -> failwith "Ran out of MIPS Registers ($t0-$t9)"

(* --- 2. IR to MIPS Mapping --- *)
let ir_to_mips (stmt : Ir.inst) : (string, Reg.t) Inst.t list = 
  match stmt with
  | MoveI (t, n) ->
      let rd = reg_alloc t in
      [Inst.Addi (rd, Reg.Zero, n)]

  | Move (t1, t2) ->
      let rd = reg_alloc t1 in
      let rs = reg_alloc t2 in
      [Inst.Move (rd, rs)]

  | BinOp (t, t1, op, t2) ->
      let rd = reg_alloc t in
      let rs = reg_alloc t1 in
      let rt = reg_alloc t2 in
      let mips_op = match op with
        | Plus  -> Inst.Add (rd, rs, Reg rt)
        | Minus -> Inst.Sub (rd, rs, Reg rt)
        | Mul   -> Inst.Mul (rd, rs, Reg rt)
        | Div   -> Inst.Div (rd, rs, Reg rt)
      in [mips_op]

  | Store (label, t) ->
      let rs = reg_alloc t in
      [Inst.Sw (rs, label)]

  | Load (t, label) ->
      let rd = reg_alloc t in
      [Inst.Lw (rd, label)]

  | Print t ->
      let rs = reg_alloc t in
      [ Inst.Addi (Reg.V0, Reg.Zero, 1); 
        Inst.Move (Reg.A0, rs); 
        Inst.Syscall ]

(* --- 3. Compilation Pipeline --- *)
let compile (prog : Ast.stmt list) : string =
  (* Step A: Lower AST to IR (Threading the symbol table) *)
  let rec lower pgm st = 
    match pgm with
    | [] -> []
    | s :: rest -> 
        let insts, next_st = translate_stmt s st in 
        insts @ lower rest next_st
  in
  let ir_list = lower prog ST.empty in

  (* Step B: Convert IR to MIPS Instructions *)
  let mips_instrs = List.concat (List.map ir_to_mips ir_list) in

  (* Step C: Stringify using Inst.pretty *)
  let pr_reg = Reg.pretty in (* Assuming Reg.pretty converts Reg.t to "$t0" etc. *)
  let lines = List.map (fun i -> "  " ^ Inst.pretty pr_reg i) mips_instrs in
  
  ".text\n.globl main\nmain:\n" ^ (String.concat "\n" lines) ^ "\n  li $v0, 10\n  syscall"


  (* avoided store and load ir -> mips *)

  (* --- 1. Register Allocation --- *)
external temp_to_int : Temp.temp -> int = "%identity"

let reg_alloc (t : Temp.temp) : Reg.t = 
  match temp_to_int t with
  | 0 -> Reg.T0 | 1 -> Reg.T1 | 2 -> Reg.T2 | 3 -> Reg.T3
  | 4 -> Reg.T4 | 5 -> Reg.T5 | 6 -> Reg.T6 | 7 -> Reg.T7
  | 8 -> Reg.T8 | 9 -> Reg.T9
  | _ -> failwith "Ran out of MIPS Registers"

(* --- 2. IR to MIPS Mapping --- *)
let ir_to_mips (stmt : Ir.inst) : (string, Reg.t) Inst.t list = 
  match stmt with
  | MoveI (t, n) ->
      let rd = reg_alloc t in
      [Inst.Addi (rd, Reg.Zero, n)]

  | BinOp (t, t1, op, t2) ->
      let rd = reg_alloc t in
      let rs = reg_alloc t1 in
      let rt = reg_alloc t2 in
      let mips_op = match op with
        | Plus  -> Inst.Add (rd, rs, Reg rt)
        | Minus -> Inst.Sub (rd, rs, Reg rt)
        | Mul   -> Inst.Mul (rd, rs, Reg rt)
        | Div   -> Inst.Div (rd, rs, Reg rt)
      in [mips_op]

  | Print t ->
      let rs = reg_alloc t in
      [ (* Load syscall code 1 for print_int *)
        Inst.Addi (Reg.V0, Reg.Zero, 1); 
        Inst.Move (Reg.A0, rs); 
        Inst.Syscall ]
   | _ -> [] 
  (* IMPORTANT: We skip 'Store' (sw) to match your target output
  | Store (_, _) -> [] 
  | _ -> [] *)

(* --- 3. Compilation Pipeline --- *)
let compile (prog : Ast.stmt list) : string =
  let rec lower pgm st = 
    match pgm with
    | [] -> []
    | s :: rest -> 
        let insts, next_st = translate_stmt s st in 
        insts @ lower rest next_st
  in
  let ir_list = lower prog ST.empty in
  let mips_instrs = List.concat (List.map ir_to_mips ir_list) in

  let pr_reg = Reg.pretty in
  let lines = List.map (fun i -> "  " ^ Inst.pretty pr_reg i) mips_instrs in
  
  ".text\n.globl main\n\nmain:\n" ^ 
  (String.concat "\n" lines) ^ 
  "\n  li $v0, 10\n  syscall"



(*spilling*)

(*ir -> mips*)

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

      (* Load t1 into $t8 if it's in memory *)
      let load1, r1 = match loc_1 with 
        | InReg r -> [], r 
        | Spilled l -> [Inst.Lw (Reg.T8, l)], Reg.T8 in
      
      (* Load t2 into $t9 if it's in memory *)
      let load2, r2 = match loc_2 with 
        | InReg r -> [], r 
        | Spilled l -> [Inst.Lw (Reg.T9, l)], Reg.T9 in

      (* Use $v1 as intermediate if result is spilled *)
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

  | _ -> []

(* --- 4. Final Compiler Assembly --- *)

let generate_data_section () =
  (* We peek at the current nextTemp counter to see how many we made *)
  let max_id = temp_to_int (Temp.newTemp ()) - 1 in
  if max_id < 10 then ""
  else
    let rec loop i acc =
      if i > max_id then acc
      else loop (i + 1) (acc ^ "temp_" ^ string_of_int i ^ ": .word 0\n")
    in
    ".data\n" ^ loop 10 ""



let compile (prog : Ast.stmt list) : string =
  (* Convert AST to IR *)
  let rec lower pgm st = 
    match pgm with
    | [] -> []
    | s :: rest -> 
        let insts, next_st = translate_stmt s st in 
        insts @ lower rest next_st
  in
  let ir_list = lower prog ST.empty in
  
  (* Generate Data Section (must do this before getting final count) *)
  let data_sec = generate_data_section () in

  (* Convert IR to MIPS instructions *)
  let mips_instrs = List.concat (List.map ir_to_mips ir_list) in

  (* Pretty print *)
  let pr_reg = Reg.pretty in
  let body = List.map (fun i -> "  " ^ Inst.pretty pr_reg i) mips_instrs in
  
  data_sec ^ "\n.text\n.globl main\n\nmain:\n" ^ 
  (String.concat "\n" body) ^ 
  "\n  li $v0, 10\n  syscall"


(* --------------------------------------- *)
  (* ir pretty printing *)


let pretty_print_ir (inst : Ir.inst) : string =
  let reg_id t = "t" ^ string_of_int (temp_to_int t) in
  match inst with
  | MoveI (t, n) -> (reg_id t) ^ " := " ^ string_of_int n
  | BinOp (res, t1, op, t2) ->
      let op_str = match op with 
        | Plus -> "+" | Minus -> "-" | Mul -> "*" | Div -> "/" in
      (reg_id res) ^ " := " ^ (reg_id t1) ^ " " ^ op_str ^ " " ^ (reg_id t2)
  | Store (name, t) -> name ^ " := " ^ (reg_id t)
  | Print t -> "print " ^ (reg_id t)
  | _ -> "unhandled IR instruction"

(*compile fn. with ir pretty printing*)

let compile (prog : Ast.stmt list) : string =
  (* 1. AST -> IR *)
  let rec lower pgm st = 
    match pgm with
    | [] -> []
    | s :: rest -> 
        let insts, next_st = translate_stmt s st in 
        insts @ lower rest next_st
  in
  let ir_list = lower prog ST.empty in
  
  (* 2. Generate IR Comments for debugging *)
  let ir_header = "# --- INTERMEDIATE REPRESENTATION ---\n" in
  let ir_body = List.map (fun i -> "#  " ^ pretty_print_ir i) ir_list in
  let ir_string = ir_header ^ (String.concat "\n" ir_body) ^ "\n# -----------------------------------\n" in

  (* 3. IR -> MIPS (Spilling logic happens here) *)
  let data_sec = generate_data_section () in
  let mips_instrs = List.concat (List.map ir_to_mips ir_list) in

  (* 4. Final Assembly Formatting *)
  let pr_reg = Reg.pretty in
  let mips_body = List.map (fun i -> "  " ^ Inst.pretty pr_reg i) mips_instrs in
  
  ir_string ^ "\n" ^ 
  data_sec ^ "\n.text\n.globl main\n\nmain:\n" ^ 
  (String.concat "\n" mips_body) ^ 
  "\n  li $v0, 10\n  syscall"


(* only top level fns*)

(* --- 4. Final Compiler Assembly --- *)


let generate_data_section () =
  let max_id = temp_to_int (Temp.newTemp ()) - 1 in
  if max_id < 10 then ""
  else
    let rec build_labels id acc =
      if id > max_id then acc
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
  
  (* Generate Data Section (must do this before getting final count) *)
  let data_sec = generate_data_section () in

  (* Convert IR to MIPS instructions *)
  let mips_instrs = List.concat (List.map ir_to_mips ir_list) in

  (* Pretty print *)
  let pr_reg = Reg.pretty in
  let body = List.map (fun i -> "  " ^ Inst.pretty pr_reg i) mips_instrs in
  
  data_sec ^ "\n.text\n.globl main\n\nmain:\n" ^ 
  (String.concat "\n" body) ^ 
  "\n  li $v0, 10\n  syscall" 

  (*compile with ir pretty printing*)

