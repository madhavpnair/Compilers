%{
open Tiger0.Ast
%}

%token <int> INT
%token <string> ID
%token PLUS MINUS MUL DIV
%token ASSIGN PRINT SEMI
%token EOF
%token LPAREN RPAREN
%token FOR TO DO DONE
%token EQ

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
  | FOR id = ID EQ c1 = INT TO c2 = INT DO s = list(stmt) DONE 
                            { For(id, c1, c2, s) }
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