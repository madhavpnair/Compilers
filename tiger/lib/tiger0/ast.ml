type expr = 
  | Const of int
  | Var of string
  | Op of expr * binOp * expr

and binOp =
  | Plus  
  | Minus
  | Mul
  | Div

type stmt =
  | Assign of string * expr
  | Print of expr

type prog = stmt list

(* let plus  e1 e2 = Op (e1, Plus, e2)
let minus e1 e2 = Op (e1, Minus, e2)
let mul e1 e2 = Op (e1, Mul, e2)
let div e1 e2 = Op (e1, Div, e2)

let binOpDenote = function
  | Plus -> Int.add
  | Minus -> Int.sub
  | Mul -> Int.mul
  | Div -> Int.div *)



