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
  | For of string * int * int * stmt list

type prog = stmt list




