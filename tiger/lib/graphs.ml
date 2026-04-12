 (* unexpected error - hash function not provided in the Int module!! - Define a custom module that perfectly matches Hashtbl.HashedType *)
module Int = struct
  type t = int
  let equal (a : int) (b : int) = a = b
  let hash (x : int) = Hashtbl.hash x
end

(*mutable graph*)
module type MGRAPH = sig  
  
  type node
  type 'a graph

  val id_of_node : node -> int (*for testing*) (* how to use node = int in testing?*) 

  val empty   : unit -> 'a graph
  val newNode : 'a graph -> 'a  -> node (*no new graph is returned . this implies graph is mutable*)
  val addEdge : 'a graph -> node -> node -> unit (*edited to take graph as input*)

  val succ    : 'a graph -> node -> node list (* look up the hash table adj*)
  val pred    : 'a graph -> node -> node list (* seperate hash table needed*)
  val label   : 'a graph -> node -> 'a

  (* val clear   : 'a graph -> unit *)
  val all     : 'a graph -> node list

end


(*maintain invariants so that the users cannot disrupt*)
(*generative module*)
module Make() : MGRAPH = struct

  module HT = Hashtbl.Make(Int)

  type node = int
  type 'a graph = {
    mutable count : int;
    adj : node list HT.t;
    pred_table : node list HT.t;
    decoration : 'a HT.t;
  }

  let newNode (g: 'a graph) (a:'a) = 
    let n = g.count in 
    g.count <- n + 1; (*since count is mutable*)
    HT.add g.decoration n a;
    HT.add g.adj n []; (*init an empty adj list for the new node *)
    HT.add g.pred_table n []; (*init an empty pred list for the new node*)
    n


  let empty() : 'a graph =
    let g : 'a graph = {
      count = 0;
      adj = HT.create 0;
      pred_table = HT.create 0;
      decoration = HT.create 0;
    } in
    g
  
  (*helper function for addEdge, pred, succ - can be used to get the adj list(successors) or predecessors*)
  let getAdj_or_pred (ht : node list HT.t ) (nod : node) : node list =
      match HT.find_opt ht nod with
        | Some neighbors -> neighbors
        | None -> []
  

  let addEdge (g : 'a graph) (node1 : node) (node2 : node) : unit =

    let checkEdgeExists (node1 : node) (node2 : node) : bool =
      List.mem node2 (getAdj_or_pred g.adj node1)
    in

    let updateAdj_or_pred () : unit =
      match checkEdgeExists node1 node2 with
        | false -> HT.replace g.adj node1 (node2 :: getAdj_or_pred g.adj node1);    
                   HT.replace g.pred_table node2 (node1 :: getAdj_or_pred g.pred_table node2)   (*HT.add shadows old data while HT.replace overwrites it*)
                   
        | true -> ()

    in
    updateAdj_or_pred ()

  let succ (g : 'a graph) (nod : node) : node list =
    getAdj_or_pred g.adj nod
  
  let pred (g : 'a graph) (nod : node) : node list =
    getAdj_or_pred g.pred_table nod
  
  let label (g : 'a graph) (nod : node) : 'a =
    match HT.find_opt g.decoration nod with
      | Some label -> label
      | None -> failwith "no label found"

  let all (g : 'a graph) : node list =
    let rec count_to_n (n : int) (acc : int list) =
      match n with 
        | -1 -> acc
        | _  -> count_to_n (n-1) (n :: acc)
    in
    count_to_n (g.count-1) []
  

  let id_of_node (n : node) : int = n (*for testing*)
    
end


(*TEST STARTS HERE*)
(*for testing*)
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

  print_endline "--- All tests passed! ---" 