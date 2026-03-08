%{
open Tiger0.Ast
%}

%token <int> INT
%token <string> ID
%token PLUS MINUS MUL DIV
%token ASSIGN PRINT SEMI
%token EOF
%token LPAREN RPAREN

%left PLUS MINUS
%left MUL DIV
%nonassoc UMINUS 

%start <prog> prog

%%

prog:
  | s = stmts EOF {s}
;

stmts:
  | s = stmt {[s]}
  | s = stmt SEMI {[s]}
  | s = stmt SEMI rest = stmts {s :: rest}
  
;

stmt:
  | id = ID ASSIGN e = expr { Assign(id, e) }
  | PRINT e = expr          { Print(e) }
;

expr:
  | i = INT                 { Const i }
  | id = ID                 { Var id }
  | e1 = expr PLUS  e2 = expr { Op(e1, Plus, e2) }
  | e1 = expr MINUS e2 = expr { Op(e1, Minus, e2) }
  | e1 = expr MUL   e2 = expr { Op(e1, Mul, e2) }
  | e1 = expr DIV   e2 = expr { Op(e1, Div, e2) }
  | MINUS e = expr %prec UMINUS { Op(Const 0, Minus, e) }
  | LPAREN e = expr RPAREN { e }
;
%%