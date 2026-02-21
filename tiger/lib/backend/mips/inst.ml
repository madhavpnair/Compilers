(*Inst Rdest, Rsrc1, Src2 supports both int and register type for Src1*)
type 'r operand =
  | Reg of 'r
  | Imm of int

type ('r, 'l) =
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
  | Bgt of 'r * 'r operand * 'l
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



let pretty_operand : 'r operand -> string = function
  | Reg r -> Reg.pretty r
  | Imm i -> string_of_int i


let pretty : ('r, 'l) -> string = function
  | Add (rd, rs, op) -> Printf.sprintf "add %s, %s, %s" (Reg.pretty rd) (Reg.pretty rs) (pretty_operand op)
  | Sub (rd, rs, op) -> Printf.sprintf "sub %s, %s, %s" (Reg.pretty rd) (Reg.pretty rs) (pretty_operand op)
  | Mul (rd, rs, op) -> Printf.sprintf "mul %s, %s, %s" (Reg.pretty rd) (Reg.pretty rs) (pretty_operand op)
  | Div (rd, rs, op) -> Printf.sprintf "div %s, %s, %s" (Reg.pretty rd) (Reg.pretty rs) (pretty_operand op)
  | Addi (rd, rs, imm) -> Printf.sprintf "addi %s, %s, %d" (Reg.pretty rd) (Reg.pretty rs) imm

  | Not (rd, rs) -> Printf.sprintf "not %s, %s" (Reg.pretty rd) (Reg.pretty rs)
  | Or (rd, rs, op) -> Printf.sprintf "or %s, %s, %s" (Reg.pretty rd) (Reg.pretty rs) (pretty_operand op)
  | Ori (rd, rs, imm) -> Printf.sprintf "ori %s, %s, %d" (Reg.pretty rd) (Reg.pretty rs) imm
  | Nor (rd, rs, op) -> Printf.sprintf "nor %s, %s, %s" (Reg.pretty rd) (Reg.pretty rs) (pretty_operand op)
  | Sll (rd, rs, imm) -> Printf.sprintf "sll %s, %s, %d" (Reg.pretty rd) (Reg.pretty rs) imm
  | Sllv (rd, rs, op) -> Printf.sprintf "sllv %s, %s, %s" (Reg.pretty rd) (Reg.pretty rs) (pretty_operand op)

  | Move (rd, rs) -> Printf.sprintf "move %s, %s" (Reg.pretty rd) (Reg.pretty rs)
  
  | J (label) -> Printf.sprintf "j %s" label
  | Jal (label) -> Printf.sprintf "jal %s" label
  | Jalr (reg) -> Printf.sprintf "jalr %s" (Reg.pretty reg)
  | Jr (reg) -> Printf.sprintf "jr %s" (Reg.pretty reg)

  | B label -> Printf.sprintf "b %s" label
  | Beq (rs, op, label) -> Printf.sprintf "beq %s, %s, %s" (Reg.pretty rs) (pretty_operand op) label
  | Beqz (rs, label) -> Printf.sprintf "beqz %s, %s" (Reg.pretty rs) label
  | Bne (rs, op, label) -> Printf.sprintf "bne %s, %s, %s" (Reg.pretty rs) (pretty_operand op) label

  | La (rd, label) -> Printf.sprintf "la %s, %s" (Reg.pretty rd) label
  | Lb (rd, label) -> Printf.sprintf "lb %s, %s" (Reg.pretty rd) label
  | Ld (rd, label) -> Printf.sprintf "ld %s, %s" (Reg.pretty rd) label
  | Lh (rd, label) -> Printf.sprintf "lh %s, %s" (Reg.pretty rd) label
  | Lw (rd, label) -> Printf.sprintf "lw %s, %s" (Reg.pretty rd) label

  | Sb (rd, label) -> Printf.sprintf "sb %s, %s" (Reg.pretty rd) label
  | Sh (rd, label) -> Printf.sprintf "sh %s, %s" (Reg.pretty rd) label
  | Sw (rd, label) -> Printf.sprintf "sw %s, % s" (Reg.pretty rd) label
  | Sd (rd, label) -> Printf.sprintf "sd %s, %s" (Reg.pretty rd) label

  | _ -> "unimplemented instruction"




                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                            