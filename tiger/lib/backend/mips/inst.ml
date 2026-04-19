(*Inst Rdest, Rsrc1, Src2 supports both int and register type for Src1*)
type 'r operand =
  | Reg of 'r
  | Imm of int

type ('l, 'r) t =
  | Add of 'r * 'r * 'r operand   
  | Sub of 'r * 'r * 'r operand
  | Mul of 'r * 'r * 'r operand
  | Div of 'r * 'r * 'r operand
  | Addi of 'r * 'r * int

  | Not of 'r * 'r
  | Or of 'r * 'r * 'r operand
  | Ori of 'r * 'r * int
  | Nor of 'r * 'r * 'r operand
  | Sll of 'r * 'r * int
  | Sllv of 'r * 'r * 'r operand
  | Srl of 'r * 'r * int
  | Srlv of 'r * 'r * 'r operand
  | Xor of 'r * 'r * 'r operand
  | Xori of 'r * 'r * int

  | B of 'l 
  | Beq of 'r * 'r operand * 'l  
  | Beqz of 'r * 'l 
  | Bne of 'r * 'r operand * 'l
  | Bnez of 'r * 'l
  | Bgt of 'r * 'r operand * 'l (*for for loop*)
  | Bgtz of 'r * 'l

  | J of 'l
  | Jal of 'l
  | Jalr of 'r
  | Jr of 'r

  | La of 'r * 'l
  | Lb of 'r * 'l
  | Ld of 'r * 'l
  | Lh of 'r * 'l
  | Lw of 'r * 'l

  | Sb of 'r * 'l
  | Sh of 'r * 'l
  | Sw of 'r * 'l
  | Sd of 'r * 'l
  
  | Move of 'r * 'r

  | Syscall
  | Label of 'l


(*pr_r is Reg.pretty function*)

let pretty_operand pr_r = function
  | Reg r -> pr_r r
  | Imm i -> string_of_int i

(* (string, reg.t)inst.t  -->  string *)
let pretty pr_r = function
  | Add (rd, rs, op) -> Printf.sprintf "add %s, %s, %s" (pr_r rd) (pr_r rs) (pretty_operand pr_r op)
  | Sub (rd, rs, op) -> Printf.sprintf "sub %s, %s, %s" (pr_r rd) (pr_r rs) (pretty_operand pr_r op)
  | Mul (rd, rs, op) -> Printf.sprintf "mul %s, %s, %s" (pr_r rd) (pr_r rs) (pretty_operand pr_r op)
  | Div (rd, rs, op) -> Printf.sprintf "div %s, %s, %s" (pr_r rd) (pr_r rs) (pretty_operand pr_r op)
  | Addi (rd, rs, imm) -> Printf.sprintf "addi %s, %s, %d" (pr_r rd) (pr_r rs) imm

  | Not (rd, rs) -> Printf.sprintf "not %s, %s" (pr_r rd) (pr_r rs)
  | Or (rd, rs, op) -> Printf.sprintf "or %s, %s, %s" (pr_r rd) (pr_r rs) (pretty_operand pr_r op)
  | Ori (rd, rs, imm) -> Printf.sprintf "ori %s, %s, %d" (pr_r rd) (pr_r rs) imm
  | Nor (rd, rs, op) -> Printf.sprintf "nor %s, %s, %s" (pr_r rd) (pr_r rs) (pretty_operand pr_r op)
  | Sll (rd, rs, imm) -> Printf.sprintf "sll %s, %s, %d" (pr_r rd) (pr_r rs) imm
  | Sllv (rd, rs, op) -> Printf.sprintf "sllv %s, %s, %s" (pr_r rd) (pr_r rs) (pretty_operand pr_r op)

  | Move (rd, rs) -> Printf.sprintf "move %s, %s" (pr_r rd) (pr_r rs)

  | Syscall -> Printf.sprintf "syscall"

  | J (label) -> Printf.sprintf "j %s" label
  | Jal (label) -> Printf.sprintf "jal %s" label
  | Jalr (reg) -> Printf.sprintf "jalr %s" (pr_r reg)
  | Jr (reg) -> Printf.sprintf "jr %s" (pr_r reg)

  | B label -> Printf.sprintf "b %s" label
  | Beq (rs, op, label) -> Printf.sprintf "beq %s, %s, %s" (pr_r rs) (pretty_operand pr_r op) label
  | Beqz (rs, label) -> Printf.sprintf "beqz %s, %s" (pr_r rs) label
  | Bne (rs, op, label) -> Printf.sprintf "bne %s, %s, %s" (pr_r rs) (pretty_operand pr_r op) label
  | Bgt (rs, op, label) -> Printf.sprintf "bgt %s, %s, %s" (pr_r rs) (pretty_operand pr_r op) label

  | La (rd, label) -> Printf.sprintf "la %s, %s" (pr_r rd) label
  | Lb (rd, label) -> Printf.sprintf "lb %s, %s" (pr_r rd) label
  | Ld (rd, label) -> Printf.sprintf "ld %s, %s" (pr_r rd) label
  | Lh (rd, label) -> Printf.sprintf "lh %s, %s" (pr_r rd) label
  | Lw (rd, label) -> Printf.sprintf "lw %s, %s" (pr_r rd) label

  | Sb (rd, label) -> Printf.sprintf "sb %s, %s" (pr_r rd) label
  | Sh (rd, label) -> Printf.sprintf "sh %s, %s" (pr_r rd) label
  | Sw (rd, label) -> Printf.sprintf "sw %s, %s" (pr_r rd) label
  | Sd (rd, label) -> Printf.sprintf "sd %s, %s" (pr_r rd) label

  | Label label -> Printf.sprintf "%s:" label  (*exclusive :*)

  | _ -> "unimplemented instruction"

(*convert label to string since our Inst.pretty accepts (string, reg.t) inst.t*)
let resolve_labels (f: 'l -> string) (instr : ('l, 'r) t) : (string,'r) t =
  let l = f in
  match instr with
  (* Instructions with labels *)
  | J lbl -> J (l lbl)
  | Jal lbl -> Jal (l lbl)
  | B lbl -> B (l lbl)
  | Beq (r, op, lbl) -> Beq (r, op, l lbl)
  | Bne (r, op, lbl) -> Bne (r, op, l lbl)
  | Beqz (r, lbl) -> Beqz (r, l lbl)
  | Bnez (r, lbl) -> Bnez (r, l lbl)
  | Bgt (r, op, lbl) -> Bgt (r, op, l lbl)
  | Bgtz (r, lbl) -> Bgtz (r, l lbl)
  | La (r, lbl) -> La (r, l lbl)
  | Lb (r, lbl) -> Lb (r, l lbl)
  | Ld (r, lbl) -> Ld (r, l lbl)
  | Lh (r, lbl) -> Lh (r, l lbl)
  | Lw (r, lbl) -> Lw (r, l lbl)
  | Sb (r, lbl) -> Sb (r, l lbl)
  | Sh (r, lbl) -> Sh (r, l lbl)
  | Sw (r, lbl) -> Sw (r, l lbl)
  | Sd (r, lbl) -> Sd (r, l lbl)
  | Label lbl -> Label (l lbl)
  
  (*partial match error debugged*)
  | Add (rd, rs, op) -> Add (rd, rs, op)
  | Sub (rd, rs, op) -> Sub (rd, rs, op) 
  | Mul (rd, rs, op) -> Mul (rd, rs, op)
  | Div (rd, rs, op) -> Div (rd, rs, op)
  | Addi (rd, rs, imm) -> Addi (rd, rs, imm)
  | Not (rd, rs) -> Not (rd, rs)
  | Or (rd, rs, op) -> Or (rd, rs, op)
  | Ori (rd, rs, imm) -> Ori (rd, rs, imm)
  | Nor (rd, rs, op) -> Nor (rd, rs, op)
  | Sll (rd, rs, imm) -> Sll (rd, rs, imm)
  | Sllv (rd, rs, op) -> Sllv (rd, rs, op)
  | Srl (rd, rs, imm) -> Srl (rd, rs, imm)
  | Srlv (rd, rs, op) -> Srlv (rd, rs, op)
  | Xor (rd, rs, op) -> Xor (rd, rs, op)
  | Xori (rd, rs, imm) -> Xori (rd, rs, imm)
  | Move (rd, rs) -> Move (rd, rs)
  | Jalr (r) -> Jalr (r)
  | Jr (r) -> Jr (r)
  | Syscall -> Syscall

 

