Here the weekly work gets updated<br>
**A more detailed version of [`CHANGELOG.md`](./CHANGELOG.md) is given at the end**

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

## 23-02-2026 to 02-03-2026
## Language with variables
created a subdirectory `tiger0`
- `ast.ml` captures the AST for tiger0
- `ir.ml` captures the AST for IR
- `temp.ml` has the `Temp` module which defines `temp` type for temporary registers some necessary functions
- The entire logic for converting the tiger0 AST to MIPS code is written in `translate.ml`. 
    - Firstly, we convert tiger0 AST statements into IR instructions. The nested instructions are now flattened
    - An [`Ocaml Map`](https://ocaml.org/docs/maps) is used to map variable names to temporaries. This symbol table has `string` as keys and `Temp.temp` as values. A temporary is generated for each user defined variable.
    - Then, we do register allocation and spilling for the generated temporaries. The first 10 temporaries are naively allocated to `t0-t9` and others are spilled to the static data segment (`.data section`) of the MIPS assembly code using `t8` and `t9` as intermediate registers. The `get_loc` function handles the register allocation and spilling. It takes a temporary and outputs a physical register or a label in the data section.
    - MIPS Instruction Selection is done by the `ir_to_mips` function.
    - The driver function `compile` takes AST statements and emits MIPS code.
- The `parser.mly` and `lexer.mll` for the tiger0 compiler is added in the directory `lib/parserlexer` and this directory has its own `dune` file to ensure `menhir` support

**NB** : The register allocation for temporaries could be done only by converting `Temp.temp -> int`

## Lab 5
## For Loops

This assignment is done by modifying the compiler for the Language with variable<br>
- Appropriate constructors are added in `ast.ml` and `ir.ml` to support for loops
- Variable scoping is done using [`Ocaml Map`](https://ocaml.org/docs/maps) data type. This is an immutable data structure. **A new symbol table is returned whenever a key-value pair is added**
- So, adding the local variables of the for loop to the symbol table does not modify the variables in the outer scope
- `st` gives the outer scope and `etap` gives the inner scope
- The scope is restored after the block by returning `st`
- Both `parser.mly` and `lexer.mll` are modified to support for loops 

## Lab 6
## Tree Intermediate Language
Three files are created in `lib/`
- `tree.ml` has modules for both **Tree IR** and **Canonical Tree IR**. The types for Tree IR and Canonical Tree IR are carefully defined in the respective modules `IR` and `Can`
- `canonise.ml` has Canonizer module which has functions to convert the Tree IR statement to Canonical IR statements
- `temp.ml` defines the signature for the TEMP module and a generative module `Make()` to output modules having the TEMP signature. Two modules called `Temp` and `Label` are generated using this. These are used for the type definitions in `tree.ml`

## Lab 7
## Basic Blocks
`basicblocks.ml` is created in `lib/` and `lib/tree.ml` is modified to solve this assignemet
- The file `basicblocks.ml` defines a module type `INST` and a functor `BasicBlocks` which takes a module of INST type and gives out a module with block building functionality
- A new module of `INST` type is defined using `Can` module in `tree.ml`

## Lab8
## Graphs
`graphs.ml` defines a module type `MGRAPH` (mutable graph). <br>
A generative module called `Make()` which takes no module and outputs a module of type `MGRAPH` is implemented in the same file.<br> All the functions defined in the signature are implemented here.



## Summary of Work

### Frontend
- The frontend support (parsing and lexing) is done for language with variables and for loop.
- This is placed in [`tiger/lib/Frontend`](./tiger/lib/Frontend) folder. This folder has a [`parser.mly`](./tiger/lib/Frontend/parser.mly), [`lexer.mll`](./tiger/lib/Frontend/lexer.mll) and an own [`dune`](./tiger/lib/Frontend/dune) file

### IR Code Generation
- A simple IR is defined for tiger0 in [`tiger/lib/tiger0/ir.ml`](./tiger/lib/tiger0/ir.ml)
- The [`tiger/lib/tiger0/translate.ml`](./tiger/lib/tiger0/translate.ml) generates flat IR instructions from AST statements
- **Tree IR** and **Canonical Tree IR** are captured in [`tiger/lib/tree.ml`](./tiger/lib/tree.ml) in respective modules
- [`tiger/lib/canonise.ml`](./tiger/lib/canonise.ml) has the `Canonizer` module which implements the **canonization** of tree IR to Canonical IR

### Basic Blocks
- [`tiger/lib/basicblocks.ml`](./tiger/lib/basicblocks.ml) has the `BasicBlocks` module which takes a module of type `INST` and outputs a **module with block building functionality**. 
- A new module `CanInst` of type `INST` is added in [`tree.ml`](./tree.ml) which uses `Can.stmt` as the instruction type.

### MIPS Emission
- The MIPS backend is captured in [`lib/backend/mips`](./tiger/lib/backend/mips/) folder.
    - [`reg.ml`](./tiger/lib/backend/mips/reg.ml) has the registers and their pretty printing
    - [`inst.ml`](./tiger/lib/backend/mips/inst.ml) captures the MIPS instructions and their pretty printing. The `resolve_label` function helps to convert label to string while pretty printing. 
    - [`mips.ml`](./tiger/lib/backend/mips/mips.ml) contains the function to convert label to string (which is fed into `resolve_label`) and the top-level function to do the pretty printing using the pretty printers for registers and instructions.
- The instruction selection for tiger0 from the simple IR is done in [`tiger/lib/tiger0/translate.ml`](./tiger/lib/tiger0/translate.ml)

### Graphs
- implemented `MGRAPH` (mutable graphs module) in [`lib/graphs.ml`](./tiger/lib/graphs.ml)

### TODO  
- **Mips emitter which takes Canonical Tree IR**<br>
- **Register allocation using Interference graph colouring**

