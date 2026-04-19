(*default*)
(* let () = print_endline "Hello!" *)

(*---------------------------------------------------*)

(*1. test mips pretty printing*)

(* module Mips = Tiger.Backend.Mips (*Mips.Mips becomes faulty*)
module Inst = Tiger.Backend.Mips.Inst
module Reg  = Tiger.Backend.Mips.Reg

let test_program : ( Mips.label, Reg.t) Inst.t list =
  let open Inst in
  [
    Add (Reg.T0, Reg.T1, Reg (Reg.T2));
    J (Mips.U "exit");
  ]

let () =
  print_endline (Mips.pretty test_program) *)


(*---------------------------------------------------------*)

(*2. test tiger0 compiler using ast*)

(* open Tiger.Tiger0
(* open Tiger.Tiger0.Ast
open Tiger.Tiger0.Translate *)

let test_compiler code =
  Printf.printf "--- Compiling Tiger0 Program ---\n%s\n\n" code;
  
  (*tiger0 AST to input*)
  let test_ast : Ast.prog = [
    Assign ("a", Const 42);
    Assign ("b", Const 39);
    Assign ("v", 
      Op (
        Op (Op (Var "a", Mul, Var "a"), Plus, Op (Var "b", Mul, Var "b")),
        Plus,
        Op (Op (Const 2, Mul, Var "a"), Mul, Var "b")
      )
    );
    Print (Var "v")
  ] in


  (*call the transaltion pipeline*)
  let mips_code = Translate.translate test_ast in
  
  Printf.printf "--- Generated MIPS Assembly ---\n%s\n" mips_code

let () = 
  test_compiler "x := 10; y := x + 5; print y; print x * y;" 
 *)


(*--------------------------------------------------------------------*)

(*3. Spill test using AST - when number of temp reg > 10*)

(* let () =
  let spill_ast : Ast.prog = [
    Assign ("huge_val", 
      Op (Const 1, Plus, 
      Op (Const 2, Plus, 
      Op (Const 3, Plus, 
      Op (Const 4, Plus, 
      Op (Const 5, Plus, 
      Op (Const 6, Plus, 
      Op (Const 7, Plus, 
      Op (Const 8, Plus, 
      Op (Const 9, Plus, 
      Op (Const 10, Plus, Const 11))))))))))
    );
    Print (Var "huge_val")
  ] in

  (* Wrap the translation in a try-catch to see the failure clearly *)
  print_endline "--- Starting Translation ---";
  (* try *)
    let result = Translate.translate spill_ast in
    print_endline "MIPS Output:";
    print_endline result
  (* with 
  | Failure msg -> 
      print_endline ("!!! Translation Failed: " ^ msg) *) *)


(*-------------------------------------------------------------------*)   
      (*TEST WITH TIGER0 SOURCE CODE*)
(*-------------------------------------------------------------------------*)
(*4. directly feed tiger0 code not ast*)

(* open Tiger
open Lexing

let compile (source_code : string) =
  let lexbuf = Lexing.from_string source_code in
  try
    (* Using the qualified namespacing from your Dune setup *)
    let ast = ParserLexer.Parser.prog ParserLexer.Lexer.read lexbuf in
    let mips_result = Tiger0.Translate.compile ast in
    
    (* print_endline "--- MIPS Output ---"; *)
    print_endline mips_result
  with
  | ParserLexer.Lexer.SyntaxError msg ->
      Printf.fprintf stderr "Lexer Error: %s\n" msg
  | ParserLexer.Parser.Error ->
      Printf.fprintf stderr "Syntax Error at offset %d\n" lexbuf.lex_curr_p.pos_cnum
  | e -> Printf.fprintf stderr "Error: %s\n" (Printexc.to_string e) 

 let () =
    
  (* let code = "x := 20 + 5 * 2; y := x / 2; print y;" in *)

  (* for spilling *)
  (* also try parentheses*)
  (* let code = "x := (1 + 2) + (3 + 4) + (5 + 6) + (7 + 8) + (9 + 10) + (11 + 12); print x;" in *)

  (* for uminus*)
  (* let code = "x := (10 + 3) * -10; print x;" in *)

  (* let code = "print y;" in *)
  

  (* test for loop support*)
  (*don't terminate statements in body with ';' but terminate the loop with 'done;'*)
  let code = "for x = 0 to 5 do print x done;" in

  compile code  *)

  
(* -----------test mutable graphs module--------------- *)

(* Notice we use Graphs.Make() here to reach into your lib/graphs.ml file!
open Tiger (*key import*)

(* 1. Define a custom module that perfectly matches Hashtbl.HashedType *)
module G = Graphs.Make()

let () =
  print_endline "--- Starting Graph Tests ---";

  let my_graph = G.empty () in

  let nA = G.newNode my_graph "Node A" in 
  let nB = G.newNode my_graph "Node B" in 
  let nC = G.newNode my_graph "Node C" in 

  Printf.printf "Added nodes with IDs: %d, %d, %d\n" (G.id_of_node nA) (G.id_of_node nB) (G.id_of_node nC);

  let all_nodes = G.all my_graph in
  Printf.printf "Total nodes in graph: %d\n" (List.length all_nodes);
  assert (List.length all_nodes = 3); 

  G.addEdge my_graph nA nB; 
  G.addEdge my_graph nB nC; 
  G.addEdge my_graph nC nA; 
  G.addEdge my_graph nA nC; 

  let a_succ = G.succ my_graph nA in
  print_endline "Successors of A (Should be C, B):";
  List.iter (fun n -> Printf.printf " - ID: %d (Label: %s)\n" (G.id_of_node n) (G.label my_graph n)) a_succ;

  let c_pred = G.pred my_graph nC in
  print_endline "Predecessors of C (Should be A, B):";
  List.iter (fun n -> Printf.printf " - ID: %d (Label: %s)\n" (G.id_of_node n) (G.label my_graph n)) c_pred;

  print_endline "--- All tests passed! ---" *)  



open Tiger
open Lexing
open Frontend



let input_file = ref ""

let set_filename filename =
  input_file := filename

let usage_msg = "Usage: dune exec tc -- <path_to_file.tig>"

let main () =
  Arg.parse [] set_filename usage_msg;

  if !input_file = "" then begin
    prerr_endline "Error: No input file provided.";
    prerr_endline usage_msg;
    exit 1
  end;

  try
    let channel = open_in !input_file in
    
   
    let lexbuf = from_channel channel in
    
   
    let ast = Parser.prog Lexer.read lexbuf in
    close_in channel;

    
    let mips_assembly = Tiger0.Translate.compile ast in

    print_endline mips_assembly

  with
  | Sys_error msg -> 
      prerr_endline ("Error opening file: " ^ msg); 
      exit 1
  | e -> 
      prerr_endline ("Compilation failed: " ^ Printexc.to_string e);
      exit 1

let () = main ()