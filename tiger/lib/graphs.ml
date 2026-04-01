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
    decoration : 'a HT.t;
  }

  let newNode g a = 
    let n = g.count in 
    g.count <- n + 1; (*since count is mutable*)
    HT.add g.decoration n a;
    HT.add g.adj n []; (*init an empty adj list for the new node *)
    n


  let empty() : 'a graph =
    let g : 'a graph = {
      count = 0;
      adj = HT.create 0;
      decoration = HT.create 0;
    } in
    g

  
  let addEdge (g : 'a graph) (node1 : node) (node2 : node) : unit =

    let getAdj (g : 'a graph) (node1 : node) : node list =
    
      match HT.find_opt g.adj node1 with
        | Some neighbors -> neighbors
        | None -> []
    in

    let checkEdgeExists (node1 : node) (node2 : node) : bool =
      List.mem node2 (getAdj g node1)
    in

    let updateAdj (adj : node list HT.t) (node1 : node) (node2 : node) : unit=
      match checkEdgeExists node1 node2 with
        | false -> HT.replace adj node1 (node2 :: getAdj g node1);    (*HT.add shadows old data while HT.replace overwrites it*)
                   HT.replace adj node2 (node1 :: getAdj g node2)     (*undirected graph*)
        | true -> ()

    in
    updateAdj g.adj node1 node2


  

end

(* no of nodes as mutable state*)
(* edge relations hashtable int : list int *)
(* decoration is a hashtable from node to 'a*)

(*hashatable is mutable unlike map*)
(* use record for graph type*)

(* use of reference*)
(* let xref = ref 0; *)
