(* Use the full path since we are outside the library *)
open Tiger
open Lexer
open Parser
(* open Tiger.Translate *)

let test_code = "
  x := 10 + 5 * 2;
  y := x / 2;
  print y;
"

let run_test () =
  print_endline "--- Starting Tiger0 Test ---";
  let lexbuf = Lexing.from_string test_code in
  try
    (* 1. Parse *)
    let ast = Parser.prog Lexer.read lexbuf in
    print_endline "Successfully Parsed AST.";

    (* 2. Translate *)
    let mips = Translate.translate ast in
    print_endline "--- Generated MIPS ---";
    print_endline mips;
    print_endline "----------------------"
  with
  | Lexer.SyntaxError msg -> 
      Printf.printf "Lexer Error: %s\n" msg
  | Parser.Error -> 
      Printf.printf "Parser Error at offset %d\n" lexbuf.lex_curr_p.pos_cnum
  | Failure msg -> 
      Printf.printf "Translation Error: %s\n" msg
  | e -> 
      Printf.printf "Unexpected Error: %s\n" (Printexc.to_string e)

let () = run_test ()