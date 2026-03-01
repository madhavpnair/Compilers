open Temp
type temp = Temp.temp

type binOp = Plus | Minus | Mul | Div

type inst = 
  | MoveI of temp * int
  | Move  of temp * temp
  | BinOp of temp * temp * binOp * temp
  | Store of string * temp
  | Load  of temp * string
  | Print of temp

type prog = inst list

