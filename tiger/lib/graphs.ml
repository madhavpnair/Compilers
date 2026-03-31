module type MGRAPH = sig  (*mutable graph*)

type node
type 'a graph

val empty   : unit -> 'a graph
val newNode : 'a graph -> 'a  -> node (*no new graph is returned . this implies graph is mutable*)
val addEdge : (node * node) -> unit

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

  (*taken from Temp module*)
  (* let v = ref 0
  let fresh () =
    let t = !nextTemp in
    nextTemp := t + 1;
    t *)
  
  let newNode g a = 
    let n = g.count in 
    g.count <- n + 1; (*since count is mutable*)
    HT.add g.decoration n a;
    n

  let empty() : 'a graph =
    let g : 'a graph = {
      count = 0;
      adj = HT.create 0;
      decoration = HT.create 0;
    };
    g
  

end

(* no of nodes as mutable state*)
(* edge relations hashtable int : list int *)
(* decoration is a hashtable from node to 'a*)

(*hashatable is mutable unlike map*)
(* use record for graph type*)

(* use of reference*)
(* let xref = ref 0; *)
