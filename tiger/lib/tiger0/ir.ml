open Temp

type t = 
  | Const of int
  | Temp of Temp.temp
  | BinOp of t * binOp * t

and binOp =
  | Plus  
  | Minus
  | Mul
  | Div

  

