## The Split up

### Frontend
- The frontend support (parsing and lexing) is done for language with variables and for loop.
- This is placed in `tiger/lib/parserLexer` folder. This folder has a `parser.mly`, `lexer.mll` and an own dune file

### IR Code Generation
- A simple IR is defined for tiger0 in `tiger/lib/tiger0/ir.ml`. The `tiger/lib/tiger0/translate.ml` generates flat IR instructions from AST statements
- **Tree IR** and **Canonical Tree IR** are captured in `tiger/lib/tree.ml` in respective modules
- `tiger/lib/canonise.ml` has the `Canonizer` module which implements the **canonization** of tree IR to Canonical IR
- `tiger/lib/basicblocks.ml` has the `BasicBlocks` module which takes a module of type `INST` and outputs the **module with block building functionality**. A new module `CanInst` of type `INST` is added in `tree.ml` which uses `Can.stmt` as instruction type.

### MIPS Emission
- The MIPS backend is captured in `lib/backend/mips` folder.
    - `reg.ml` has the registers and their pretty printing
    - `inst.ml` captures the MIPS instructions and their pretty printing. The `resolve_label` function helps to convert label to string while pretty printing. 
    - `mips.ml` contains the function to convert label to string (which is fed into `resolve_label`) and the top-level function to do the pretty printing using the pretty printers for registers and instructions.
- The instruction selection for tiger0 from the simple IR is done in `tiger/lib/tiger0/translate.ml`

### Graphs
- implemented `MGRAPH` (mutable graphs module)

### TODO  
**Mips emitter which takes Canonical Tree IR**<br>
**Register allocation using Interference graph colouring**

