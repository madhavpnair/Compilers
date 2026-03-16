open Temp
type temp = Temp.temp
type label = Temp.label

type binOp = Plus | Minus | Mul | Div
type var = string

type inst = 
  | MoveI of temp * int
  | Move  of temp * temp
  | BinOp of temp * temp * binOp * temp
  | Store of string * temp
  | Load  of temp * string
  | Print of temp
  | Label of label
  | Jump of label
  | JumpIfGreater of temp * temp * label

type prog = inst list

