open Tiger
open Basicblocks

(*---TEST FOR BASIC BLOCKS---*)
(*here goes a standalone test for basic blocks w/o any dependencies on other modules*)

(*writing a simple statement type for being the DummyInst.t of the DummyInst module of INST type*)

type dummy_label = string

type dummy_stmt = 
  | LABEL of dummy_label
  | JUMP of dummy_label
  | CJUMP of dummy_label * dummy_label (*true label * false label*)
  | MOVE 
  | EXP 
  | LABEL_JUMP of dummy_label * dummy_label  (*both label and jump*)

(*this dummy module helps us to test the basicblocks w/o taking CanInst module as input*)
module DummyInst : INST with type t = dummy_stmt = struct
  type t = dummy_stmt

  let isJumpLike (t : t) : bool =
    match t with
    | JUMP _  -> true
    | CJUMP _ -> true
    | _ -> false

  let isTarget (t : t) : bool =
    match t with
    | LABEL _ -> true
    | _ -> false
end



module BB = BasicBlocks(DummyInst)

let () =
  print_endline "----- Starting Basic Blocks Test ------\n";


  let test_stmts = [
    LABEL "L_start";
    MOVE;
    CJUMP ("L_true", "L_false");
    
    LABEL "L_true";
    EXP;
    JUMP "L_done";
    
    LABEL "L_false";
    EXP;
    JUMP "L_done";

    LABEL_JUMP ("L_testl", "L_testj");

    LABEL "L_done";
    MOVE;
    LABEL_JUMP ("L_halt", "L_halt");
  ] in

  (* Run the algorithm *)
  let blocks = BB.basicBlocks test_stmts in

  Printf.printf "Total basic blocks generated: %d\n\n" (List.length blocks);

  (* Helper to print the dummy instructions *)
  let print_inst inst = 
    match inst with
    | LABEL l -> Printf.printf "  [Target]   LABEL %s\n" l
    | JUMP l  -> Printf.printf "  [Jump]     JUMP to %s\n" l
    | CJUMP (l1, l2) -> Printf.printf "  [Jump]     CJUMP to %s or %s\n" l1 l2
    | MOVE    -> print_endline "  [Ordinary] MOVE"
    | EXP     -> print_endline "  [Ordinary] EXP"
    | LABEL_JUMP (l1, l2) -> Printf.printf "  [BOTH]     LABEL %s + JUMP to %s\n" l1 l2
  in

  (* Print the separated blocks *)
  
  let print_basic_block index instructions =
    let block_number = index + 1 in
    let num_instructions = List.length instructions in
    
    Printf.printf "--- Block %d (Size: %d) ---\n" block_number num_instructions;
    List.iter print_inst instructions;
    print_newline ();
  in 

  (*iteration + indexing*)
  List.iteri print_basic_block blocks;

  print_endline "Test Finished"