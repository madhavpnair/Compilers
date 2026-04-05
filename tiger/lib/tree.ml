open Temp
type binop = PLUS | MINUS | MUL | DIV
            | AND | OR
            | LSHIFT | RSHIFT | ARSHIFT | XOR

type relop = EQ | NEQ | LT | GT | LE | GE
            | ULT | ULE | UGT | UGE


(*TreeIR*)
module IR = struct
  type eexpr =
  | CONST of int
  | NAME of Label.t
  | TEMP of Temp.t
  | BINOP of binop * eexpr * eexpr
  | MEM of eexpr
  | CALL of eexpr * eexpr list 
  | ESEQ of stmt * eexpr 

and stmt =
  | MOVE of eexpr * eexpr
  | EXP of eexpr
  | JUMP of eexpr * Label.t list
  | CJUMP of relop * eexpr * eexpr * Label.t * Label.t
  | SEQ of stmt * stmt
  | LABEL of Label.t
end

(*Canonical IR*)
module Can  = struct
    type expr =
    | CONST of int
    | NAME of Label.t
    | TEMP of Temp.t
    | BINOP of binop * expr * expr
    | MEM of expr
    | CALL of expr * expr list  

    type stmt =
    | MOVE of expr * expr
    | EXP of expr
    | JUMP of expr * Label.t list
    | CJUMP of relop * expr * expr * Label.t * Label.t
    | LABEL of Label.t
    

    type stmts = stmt list     (*SEQs are destroyed*)
    type eexpr = stmts * expr  (*lift ESEQs*)

end

