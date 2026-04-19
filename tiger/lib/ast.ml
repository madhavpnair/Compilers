(*tiger ast goes here*)

(*ref : Appel's book*)

(*pos locates a token in the source text - crucial for error reporting , pos as record keeps the coordinates (line,column)*)
type pos = int
type symbol = string 

type var = 
  | SimpleVar of symbol * pos             (*x*)
  | FieldVar of var * symbol * pos        (*person.name*)
  | SubscriptVar of var * exp * pos       (*arr[i]*)

and exp =
  | VarExp of var
  | NilExp
  | IntExp of int
  | StringExp of string * pos
  | CallExp of { func: symbol; args: exp list; pos: pos }      (* f(a,b)*)
  | OpExp of { left: exp; oper: oper; right: exp; pos: pos }   (* a+1 *)
  | RecordExp of { fields: (symbol * exp * pos) list; typ: symbol; pos: pos }
  | SeqExp of (exp * pos) list  (* e1;e2 *)
  | AssignExp of { var: var; exp: exp; pos: pos }    (* x := 5 *)
  | IfExp of { test: exp; then': exp; else': exp option; pos: pos }    (* if a then b else c *)
  | WhileExp of { test: exp; body: exp; pos: pos }
  | ForExp of { var: symbol; escape: bool ref; lo: exp; hi: exp; body: exp; pos: pos }
  | BreakExp of pos
  | LetExp of { decs: dec list; body: exp; pos: pos }
  | ArrayExp of { typ: symbol; size: exp; init: exp; pos: pos }

and dec =
  | FunctionDec of fundec list   (* function f() = 0 *)
  | VarDec of { name: symbol; escape: bool ref; typ: (symbol * pos) option; init: exp; pos: pos }  (* var x : int := 0 *)
  | TypeDec of type_dec list     (* type myint = int *)

and type_dec = { name: symbol; ty: ty; pos: pos }

and ty =
  | NameTy of symbol * pos
  | RecordTy of field list
  | ArrayTy of symbol * pos

and oper = 
  | PlusOp | MinusOp | TimesOp | DivideOp
  | EqOp | NeqOp | LtOp | LeOp | GtOp | GeOp

and field = { name: symbol; escape: bool ref; typ: symbol; pos: pos }

and fundec = { 
  name: symbol; 
  params: field list; 
  result: (symbol * pos) option; 
  body: exp; 
  pos: pos 
}