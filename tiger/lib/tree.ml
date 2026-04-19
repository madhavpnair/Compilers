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


(*this module is compatible for BasicBlocks functor*)

module CanInst = struct           (**structural subtyping will treat CanInst as INST type, also type t is not opaque**)
      type t = Can.stmt
      let isJumpLike (t : Can.stmt) : bool =
        match t with
            | JUMP (e, llst) -> true
            | CJUMP (op, e1, e2, l1, l2) -> true
            | _ -> false
        
      let isTarget (t : Can.stmt) : bool =
        match t with
            | LABEL l -> true
            | _ -> false

end


(*pretty printer for Canonical IR - added to_string function in Temp for this*)
module IRPrint = struct

  let print_binop (op : binop) : string = 
    match op with
     | PLUS -> "PLUS"
     | MINUS -> "MINUS"
     | MUL -> "MUL"
     | DIV -> "DIV"
     | AND -> "AND"
     | OR -> "OR"
     | LSHIFT -> "LSHIFT"
     | RSHIFT  -> "RSHIFT"
     | ARSHIFT -> "ARSHIFT"
     | XOR -> "XOR"

  let rec expr_to_string = function
    | Can.CONST i -> string_of_int i
    | Can.NAME l  -> Label.to_string l
    | Can.TEMP t  -> Temp.to_string t
    | Can.MEM e   -> Printf.sprintf "MEM(%s)" (expr_to_string e)
    | Can.BINOP (op, e1, e2) -> 
        Printf.sprintf "BINOP(%s, %s, %s)" (print_binop op ) (expr_to_string e1) (expr_to_string e2)
    | Can.CALL (f, args) ->
        let arg_str = String.concat ", " (List.map expr_to_string args) in
        Printf.sprintf "CALL(%s, [%s])" (expr_to_string f) arg_str

  let stmt_to_string = function
    | Can.MOVE (e1, e2) -> 
        Printf.sprintf "  MOVE(%s, %s)" (expr_to_string e1) (expr_to_string e2)
    | Can.EXP e -> 
        Printf.sprintf "  EXP(%s)" (expr_to_string e)
    | Can.JUMP (e, _) -> 
        Printf.sprintf "  JUMP(%s)" (expr_to_string e)
    | Can.CJUMP (_, e1, e2, t, f) -> 
        Printf.sprintf "  CJUMP(%s, %s, T:%s, F:%s)" 
          (expr_to_string e1) (expr_to_string e2) (Label.to_string t) (Label.to_string f)
    | Can.LABEL l -> 
        Printf.sprintf "LABEL %s:" (Label.to_string l)
end


