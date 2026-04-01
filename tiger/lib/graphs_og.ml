(* unexpected error - hash function not provided in the Int module!! - Define a custom module that perfectly matches Hashtbl.HashedType
(* module Int = struct
  type t = int
  let equal (a : int) (b : int) = a = b
  let hash (x : int) = Hashtbl.hash x
end *)

(* module type MGRAPH = sig  (*mutable graph*)

type node
type 'a graph

val empty   : unit -> 'a graph
val newNode : 'a graph -> 'a  -> node (*no new graph is returned . this implies graph is mutable*)
(* val addEdge : (node * node) -> unit *)
val addEdge : 'a graph -> node -> node -> unit

val succ    : 'a graph -> node -> node list (* look up the hash table*)
val pred    : 'a graph -> node -> node list (* seperate hash table needed*)
val label   : 'a graph -> node -> 'a

(* val clear   : 'a graph -> unit *)
val all     : 'a graph -> node list

end


module type MG = sig
  type node
end

(*maintain invariants so that the users cannot disrupt*)
(*generative module*)
module Make() : MG = struct
  module HT = Hashtbl.Make(Int)
  type node = int
  type 'a graph = {
    mutable count : int;
    adj : node list HT.t;
    decoration : 'a HT.t;
  }

  let newNode g a = 
    let n = g.count in 
    g.count <- n + 1; (*since count is mutable*)
    HT.add g.decoration n a;
    (* HT.add g.adj n []; init an empty adj list for the new node *)
    n

  let empty() : 'a graph =
    let g : 'a graph = {
      count = 0;
      adj = HT.create 0;
      decoration = HT.create 0;
    };
    g



  let addEdge g : 'a graph node1 : node node2 : node =

    let getAdj g node1 =
      match HT.find_opt adj node1 with
        | Some neighbors -> neighbors
        | None -> []
    in

    let checkEdgeExists node1 : node node2 : node =
      List.mem node2 getAdj g node1
    in

    let updateAdj adj : node list HT.t node1 : node node2 : node =
      match checkEdgeExists node1 node2 with
        | false -> HT.replace adj node1 (HT.find adj node1 :: node2)
        | true -> adj

    in
    g.adj <- updateAdj g.adj node1 node2

 

end 

  (* let addEdge g node node =
    let updateAdj adj : node list HT.t  node1 : node node2 : node =
      let adj.find node1 in  *)

(* end *)

(* no of nodes as mutable state*)
(* edge relations hashtable int : list int *)
(* decoration is a hashtable from node to 'a*)

(*hashatable is mutable unlike map*)
(* use record for graph type*)

(* use of reference*)
let xref = ref 0; *)


(* unexpected error - hash function not provided in the Int module!! - Define a custom module that perfectly matches Hashtbl.HashedType *)
module Int = struct
  type t = int
  let equal (a : int) (b : int) = a = b
  let hash (x : int) = Hashtbl.hash x
end

module type MGRAPH = sig  (*mutable graph*)

type node
type 'a graph

val empty   : unit -> 'a graph
val newNode : 'a graph -> 'a  -> node (*no new graph is returned . this implies graph is mutable*)
(* val addEdge : (node * node) -> unit *)
val addEdge : 'a graph -> node -> node -> unit

val succ    : 'a graph -> node -> node list (* look up the hash table*)
val pred    : 'a graph -> node -> node list (* seperate hash table needed*)
val label   : 'a graph -> node -> 'a

(* val clear   : 'a graph -> unit *)
val all     : 'a graph -> node list

end


module type MG = sig
  type node
end

(*maintain invariants so that the users cannot disrupt*)
(*generative module*)
module Make() : MG = struct
  module HT = Hashtbl.Make(Int)
  type node = int
  type 'a graph = {
    mutable count : int;
    adj : node list HT.t;
    pred_table : node list HT.t;
    decoration : 'a HT.t;
  }

  let newNode g a = 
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
      decoration = HT.create 0;
    } in
    g


  let addEdge (g : 'a graph) (node1 : node) (node2 : node) : unit =


    (* let getAdj (g : 'a graph) (node1 : node) : node list =
      match HT.find_opt g.adj node1 with
        | Some neighbors -> neighbors
        | None -> []
    in *)

    (*can be used to get the adj list(successors) or predecessors*)
    let getAdj_or_pred (ht : node list HT.t ) (nod : node) : node list =
      match HT.find_opt ht node1 with
        | Some neighbors -> neighbors
        | None -> []
    in

    let checkEdgeExists (node1 : node) (node2 : node) : bool =
      List.mem node2 (getAdj_or_pred g.adj node1)
    in

    let updateAdj (adj : node list HT.t) (node1 : node) (node2 : node) : unit=
      match checkEdgeExists node1 node2 with
        | false -> HT.replace adj node1 (node2 :: getAdj_or_pred g.adj node1);    
                   HT.replace pred_table node2 (node1 :: getAdj_or_pred g.pred_table node2)   (*HT.add shadows old data while HT.replace overwrites it*)
                   
        | true -> ()

    in
    updateAdj g.adj node1 node2

  let succ (g : 'a graph) (nod : node) : node list =
    getAdj_or_pred g nod
  
  let pred (g : 'a graph) (nod : node) : node list =
    getAdj_or_pred g nod


  

end

(* no of nodes as mutable state*)
(* edge relations hashtable int : list int *)
(* decoration is a hashtable from node to 'a*)

(*hashatable is mutable unlike map*)
(* use record for graph type*)

(* use of reference*)
(* let xref = ref 0; *)
 *)


 (*latest------------------------------------------*)



