Here the weekly work gets updated

## 02-02-2026 to 09-02-2026<br>
created a copy of the [stackmachine repo](https://gitlab.com/piyush-kurur/stackmachine-ocaml)  and extended it to support `division` and `parentheses`
### Division support
- captured the `binOp` `Div(/)` in `ast.ml` and implemented in `machine.ml`
- included it as a valid token `DIV` in `lexer.mll`
- included the token in `parser.mly` with correct operator precedence and updated the grammar. 
### Parentheses support
- matched parentheses `(`,`)` to valid tokens `START_PAREN` and `END_PAREN` in `lexer.mll`
- included this grouping of `expr` in the grammar specifications in `parser.mly`
