### Do's and Dont's
- add necessary `.gitignore` files before pushing any code
- do dune build and check before commiting
## parsing parentheses
- parentheses don't need explicit precedence declaration
- they override precedence by forcing the exp to be parsed as a unit
- parentheses are handled directly in the grammar
```expr:<br>
  | expr PLUS expr
  | expr TIMES expr
  | LPAREN expr RPAREN -  (*treat as a complete exp*)
  | INT
```



## shift-reduce conflicts

shift > reduce<br>
while doing if then else vs. if then <br>
update the grammar with appropriate precedences to avoid such conflicts



## mips ast (exercise)

capture necessary registers<br>
ignore floating point reg<br>
capture load-store, arithmetic, bitwise operations


## flat vs. hierarchial approach
flat :- all instructions in one type<br>
emit in maximal munch algorithm during instruction selection phase prefers this approach
```
type ('l, 'r) t =
  (* Arithmetic *)
  | Add  of 'r * 'r * 'r
  | Addi of 'r * 'r * int
  (* Logical *)
  | And  of 'r * 'r * 'r
  | Ori  of 'r * 'r * int
  (* Control *)
  | Beq  of 'r * 'r * 'l
```

hierarchial :- sub-types for each category<br>
double unwrapping required<br>

```
type 'r arithmetic = Add of 'r * 'r * 'r | Sub of 'r * 'r * 'r
type 'l jump = J of 'l | Jal of 'l

type ('l, 'r) t = 
  | Arith of 'r arithmetic
  | Control of 'l jump
  (* This makes code like: match inst with | Arith (Add (rd, rs, rt)) -> ... *)
```

## add Rdest, Rsrc1, Src2
```The assembler will translate the more general form of an instruction (e.g., add) into the immediate form (e.g.,addi) if the second argument is constant.```
here `Src2` supports both int and register<br>
- use the abstract way rather than the flattened way ie.,<br>

``` 
type ('r,'l) t =
          ...........
          | Add  'r * 'r * 'r operand
          | Addi 'r * 'r * 'r
          ............
```
```
type 'r operand =
        | Reg of 'r
        | Imm of int
```
- extend this to all similar instructions<br>
- add format_op for pretty printing operand<br>
- be careful during the register allocation (liveness analysis or variables in use -> registers)
```
let use = function
  | Add (_, rs, Reg rt) -> [rs; rt] (* Two registers used *)
  | Add (_, rs, Imm _)  -> [rs]     (* Only one register used *)
  | _ -> []
```

## Signatures of some functions
1. `Reg.pretty` : Reg.t -> string
2. `Inst.pretty` : (string, Reg.t)Inst.t -> string


## language with variables
- tiger -> intermediate code -> mips assembly
- int. language has ast but no lexer , parser
- make system calls
- ast of language, ast of IL, reg. allocation, lexer and parser for beginning language 
- assuming pretty printing for mips already done 
- mips with label as strings and reg. as temp. variables
- start from v

### v to mips
```
a := 42
b := 100
v : = a * a + b * b + 2 * a * b
print v
```
#### IR code (Intermediate representation)
- use temp reg here and do reg allocation in next step
- t0, t1,.. are temporary values
- symbol table maps program variables to temp. variables
- make use of polymorphic reg, instr types implemented in mips
```
t0 := 42
t1 := 100
t2 := t0  * t0
t3 := t1  * t1
t4 := t0 * t1
t5 := 2  * t4
t6 := t2 + t3
t7 := t5 + t6
print t7
```
- now let us convert this to mips assembly manually<br>
- this step is `Instruction Selection`<br>

```
li $1,42
li $2, 100
mult $3, $1, $1
mult $4, $2, $2
mult $5, $1, $2
li $6, 2
mult $7, $5, $6
add $7, $3, $4
add $8, $6, $7
addi $2, $0, 1
add $4, $0, $8
syscall 


```
- tiger 1 = tiger0 + non-recursive functions
- no pp for ir


- tiger 0 = ast + lexer + parser + IR ast + reg allocation + pp


## temp module

- `module type TEMP` is the signature. It tells other modules what they are allowed to see and use, while hiding the internal details
<br>
- `struct` ... `end` is the implementation 
- `module temp : TEMP` forces `struct` to match the `sig`

## flow
1. tiger0(tree) --> IR(flat)
2. IR --> mips asm
<br>

1. munching
2. register allocation


- IR ast should be flattened , no recursive definitions are allowed
- each IR inst should correspond to some mips inst

## TAC - Three Address Code
<!-- - a := b ∘ c
- a := b ∘ constant

where a, b, c are registers -->

keeping `BinOp` strictly as `temp * temp * binOp * temp` to be MIPS compatible and for easy MIPS emission

### register allocation and spilling
- we generate temp reg corresponding to each variable
- later these temp reg are mapped to **MIPS reg (t0-t9) or (t0-t7)** / **named labels in MIPS `.data` section** before ir -> mips conversion
- mips assembler maps these labels to specific 32-bit addresses in the Static Data Segment of RAM - **Static Memory Allocation**

## for loop support
- labelling start point, end point
- nesting and scopes
- `label` instead of `temp`
- additional todo is implement gotos within the loop body
- edit parser to parse for loops 

### Tree IR
- chapter 7,8 of the book
- ir -> mips
- later tiger -> ir only required
- canonical form 
- higher order functions are captured by CALL of expr * expr list
  - tiger needs CALL of Temp.label * expr list
- MEM for pointer expressions
- ESEQ not in canonical form
- task 1 : arbitrary tree ir -> canonical form (canonisation)
- task 2 : canonical form -> mips (instruction selection)
- static link is an argument generated by the compiler in case of nested function calls
- polymorphic variant types in ocaml

- ocaml modules - applicative (default), generative
- Make() as generative module for Label and Var
- Canonical types cannot have side 
- module Can and IR
- map function map f (s e) = (s, f e)
- canE : ir.exp -> can.eexp
- for every constructor of IR.exp , create smart constructors in Can.eexp

- rec canE 
 | IR.Mem e -> canE.Mem(canE e)

- commute

## Basic blocks
- complete basic blocks algo which take Can.stmts as input

```
module type INST = sig
  type t
  valisjumplike
  valistargetlike : t->bool
```
- update tree.can