## Summary of Work

### Frontend
- The frontend support (parsing and lexing) is done for language with variables and for loop.
- This is placed in `tiger/lib/parserLexer` folder.

### IR Code Generation
- A simple IR is defined for tiger0.
- Generated flat IR instructions from tiger0 AST statements
- **Tree IR** and **Canonical Tree IR** are captured in respective modules
- **Canonization** of tree IR to Canonical IR is done

### Basic Blocks
- Implemented the **basic block algorithm** and completed the **BasicBlocks** module
- Added new module of **INST** type using Canonical IR module for splitting into basic blocks

### MIPS Emission
- Captured the MIPS ISA (registers and instructions)
- Pretty printing of MIPS instructions is done
- MIPS code emission from the IR for tiger0 AST is done

### Graphs
- implemented `MGRAPH` (mutable graphs module)


## TODO  
- **Translate tiger1 AST to Tree IR**
- **Mips emitter which takes Canonical Tree IR**
- **Register allocation using Interference graph colouring**


**See `docs.md` for a detailed breakdown and file structure**
