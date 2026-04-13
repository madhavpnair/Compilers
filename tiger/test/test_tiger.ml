open Tiger
open Tree
open Canonise 
open Temp
open Basicblocks

(* --- Helper for printing Basic Blocks --- *)
let print_basic_blocks blocks =
  List.iteri (fun i block ->
    Printf.printf "  [Block %d]\n" i;
    List.iter (fun s -> print_endline ("    " ^ IRPrint.stmt_to_string s)) block
  ) blocks

(* --- Test 1: Nested ESEQ Lifting --- *)
let run_test_1 () =
  print_endline "\n--- Test 1 (Nesting) ---";
  let t1 = Temp.fresh () in
  let t2 = Temp.fresh () in
  let test_eseq_nesting = 
    IR.ESEQ(
      IR.MOVE(IR.TEMP t1, IR.CONST 10),
      IR.ESEQ(
        IR.MOVE(IR.TEMP t2, IR.CONST 20),
        IR.BINOP(PLUS, IR.TEMP t1, IR.TEMP t2)
      )
    ) in
  let (stmts, expr) = Canonizer.canonize_expr test_eseq_nesting in
  List.iter (fun s -> print_endline (IRPrint.stmt_to_string s)) stmts;
  Printf.printf "Final Expression: %s\n" (IRPrint.expr_to_string expr)

(* --- Test 2: Commutation Conflict --- *)
let run_test_2 () =
  print_endline "\n--- Test 2 (Commute Conflict) ---";
  let t1 = Temp.fresh () in
  let e1 = IR.MEM(IR.TEMP t1) in
  let s2 = IR.MOVE(IR.MEM(IR.TEMP t1), IR.CONST 99) in 
  let e2 = IR.CONST 5 in
  let test_commute = IR.BINOP(PLUS, e1, IR.ESEQ(s2, e2)) in
  
  let (stmts, expr) = Canonizer.canonize_expr test_commute in
  List.iter (fun s -> print_endline (IRPrint.stmt_to_string s)) stmts;
  Printf.printf "Final Expression: %s\n" (IRPrint.expr_to_string expr)

(* --- Test 3: Call Lifting --- *)
let run_test_3 () =
  print_endline "\n--- Test 3 (Call Lifting) ---";
  let test_call = IR.BINOP(MUL, 
    IR.CALL(IR.NAME (Label.fresh()), [IR.CONST 4]),
    IR.CONST 2
  ) in
  let (stmts, expr) = Canonizer.canonize_expr test_call in
  List.iter (fun s -> print_endline (IRPrint.stmt_to_string s)) stmts;
  Printf.printf "Final Expression: %s\n" (IRPrint.expr_to_string expr)

(* --- Test 4: Full Statement + Basic Blocks --- *)
let run_test_4 () =
  print_endline "\n--- Test 4 (Complex Stmt & Blocks) ---";
  let complex_stmt = 
    IR.SEQ(
      IR.LABEL (Label.fresh()),
      IR.EXP (
        IR.BINOP(PLUS, 
          IR.ESEQ(IR.MOVE(IR.TEMP (Temp.fresh()), IR.CONST 1), IR.CONST 2),
          IR.CALL(IR.NAME (Label.fresh()), [])
        )
      )
    ) in
  let canonical_list = Canonizer.canonize_stmt complex_stmt in
  print_endline "Full Canonical List:";
  List.iter (fun s -> print_endline (IRPrint.stmt_to_string s)) canonical_list;
  
  print_endline "\nPartitioned into Basic Blocks:";
  let module BB = BasicBlocks(CanInst) in
  let blocks = BB.basicBlocks canonical_list in
  print_basic_blocks blocks

(* --- Entry Point --- *)
let () =
  run_test_1 ();
  run_test_2 ();
  run_test_3 ();
  run_test_4 ();
  print_endline "\n--- All Tests Finished ---"