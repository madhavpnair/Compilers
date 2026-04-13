(*TEST STARTS HERE*)
(*for testing*)

open Tiger
open Graphs

module G = Make()
let () =
  print_endline "--- Starting Graph Tests ---";

  (*test G.empty and G.newNode*)
  let my_graph = G.empty () in
  let nA = G.newNode my_graph "Node A" in 
  let nB = G.newNode my_graph "Node B" in 
  let nC = G.newNode my_graph "Node C" in 

  Printf.printf "Added nodes with IDs: %d, %d, %d\n" (G.id_of_node nA) (G.id_of_node nB) (G.id_of_node nC);


  let all_nodes = G.all my_graph in
  let int_all_nodes = List.map G.id_of_node all_nodes in 
  let s = String.concat ", " (List.map string_of_int int_all_nodes) in
  Printf.printf "All nodes in graph: [%s]\n" s;
  assert (List.length all_nodes = 3);
  
  (** this fails since structute of 'a graph is hidden in sig **)
  (* let total_no_nodes = my_graph.count in
  Printf.printf "total number of nodes in graph : %d\n" total_no_nodes *)
  
  (*test G.addEdge*)
  G.addEdge my_graph nA nB; 
  G.addEdge my_graph nB nC; 
  G.addEdge my_graph nC nA; 
  G.addEdge my_graph nA nC; 


  (*helper for printing the node list with labels*)
  let print_node n = 
    Printf.printf " - ID: %d (Label: %s)\n" (G.id_of_node n) (G.label my_graph n)
  in

  (*test G.succ*)
  let a_succ = G.succ my_graph nA in
  print_endline "Successors of A (Should be C, B):";
  List.iter print_node a_succ;

  (*test G.pred*)
  let c_pred = G.pred my_graph nC in
  print_endline "Predecessors of C (Should be A, B):";
  List.iter print_node c_pred;

  print_endline "--- All tests passed ---" 