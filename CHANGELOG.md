Here the weekly work gets updated

## 02-02-2026 to 09-02-2026
## Stack Machine
created a copy of the [stackmachine repo](https://gitlab.com/piyush-kurur/stackmachine-ocaml)  and extended it to support `division` and `parentheses`
### Division support
- captured the `binOp` `Div(/)` in `ast.ml` and implemented in `machine.ml`
- included it as a valid token `DIV` in `lexer.mll`
- included the token in `parser.mly` with correct operator precedence and updated the grammar. 
### Parentheses support
- matched parentheses `(`,`)` to valid tokens `START_PAREN` and `END_PAREN` in `lexer.mll`
- included this grouping of `expr` in the grammar specifications in `parser.mly`

## 09-02-2026 to 16-02-2026
## Starting with the tiger compiler
initialized a new dune project `tiger` and setup the initial directory structure
- The public name in dune is changed to tc
- `tiger/lib/` contains `ast.ml` which captures the ast of the source language (tiger), `parser.mly` for the `menhir` source for the tiger language parser and `lexer.mll` will have the `ocamllex` source for the lexer
- `tiger/lib/backend` contains the `/mips` where the code relevant to MIPS target goes including `ast.ml` for MIPS assembly language

## 16-02-2026 to 23-02-2026
## The MIPS Backend
created `tiger/lib/backend/mips` for capturing the ISA of mips and pretty printing
- `reg.ml` captures all 32 registers in `Reg.t`and has function for pretty printing all those registers
- `inst.ml` captures the essential mips instructions in `Inst.t`, and has functions to resolve the `label` type to `string` type and pretty print the instructions
- `mips.ml` combines the two modules and pretty prints mips assembly code
- tested this backend assembly emission


