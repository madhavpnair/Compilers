
open Tree
open Temp

module Canonizer = struct

  let rec canonize_expr (e : IR.eexpr) : Can.eexpr =

    match e with

        | IR.CONST i  -> ([], Can.CONST i)
        | IR.NAME lbl -> ([], Can.NAME lbl)
        | IR.TEMP t   -> ([], Can.TEMP t)
        | IR.BINOP (op, e1, e2) -> let (s1, ce1) = canonize_expr e1 in
                                   let (s2, ce2) = canonize_expr e2 in
                                   
                                   (*taken from the book*)
                                   let is_commute ((s : Can.stmts), (e :Can.expr)) : bool =
                                      match (s, e) with
                                          | ([],_) -> true
                                          | (_, Can.CONST _) -> true
                                          | (_, Can.NAME _) -> true
                                          | ([Can.EXP (Can.CONST _)], _) ->true
                                          | _ -> false
                                   in

                                   if is_commute(s2, ce1) then
                                      (s1 @ s2, Can.BINOP (op, ce1, ce2))

                                   else (*not safe to commute - stash ce1 in t and later use t in BINOP*)
                                      let t = Temp.fresh() in
                                      let stash_ce1 = [Can.MOVE (Can.TEMP t, ce1)] in
                                      (s1 @ stash_ce1 @ s2, Can.BINOP(op, Can.TEMP t, ce2))


        | IR.MEM e -> let (s, ce) = canonize_expr e in
                      (s, Can.MEM ce)

        | IR.CALL (e, elst)  -> 
                      let (se, ce) = canonize_expr e in
                      let carg = List.map canonize_expr elst in
                      let sarg = List.concat (List.map fst carg) in  (*list of every side effect from every argument*)
                      let earg = List.map snd carg in
                      let t = Temp.fresh() in
                      let call_stmt = Can.MOVE(Can.TEMP t, Can.CALL (ce, earg)) in (*CALL as a direct subexpression of MOVE*)
                      (se @ sarg @ [call_stmt], Can.TEMP t)

        | IR.ESEQ (s, e) ->
                      let cst = canonize_stmt s in
                      let (st ,ce) = canonize_expr e in
                      (cst @ st, ce)
        

  and canonize_stmt (s : IR.stmt ) : Can.stmt list =

    match s with

      | IR.MOVE (e1, e2) -> let (s1, ce1) = canonize_expr e1 in
                            let (s2, ce2) = canonize_expr e2 in
                            s1 @ s2 @ [Can.MOVE (ce1, ce2)]
      
      | IR.EXP e  -> let (s, e) = canonize_expr e in
                    s @ [Can.EXP e]
      
      | IR.JUMP (e, llst) -> let(s, ce) = canonize_expr e in      (*llst is list of labels*)
                            s @ [Can.JUMP(ce, llst)]
      
      | IR.CJUMP (op, e1, e2, l1, l2) -> let (s1, ce1) = canonize_expr e1 in
                                        let (s2, ce2) = canonize_expr e2 in
                                        s1 @ s2 @ [Can.CJUMP (op, ce1, ce2, l1, l2)]

      | IR.SEQ (s1, s2) -> let cs1 = canonize_stmt s1 in
                          let cs2 = canonize_stmt s2 in
                          cs1 @ cs2 
      
      | IR.LABEL lbl    -> [Can.LABEL lbl]


end



module CanInst = struct           (*structural subtyping will treat CanInst as INST type*)
      type t = Can.stmt
      let isJumpLike (t : Can.stmt) : bool =
        match t with
            | JUMP (e, llst) -> true
            | CJUMP (op, e1, e2, l1, l2) -> true
            | _ -> false
        
      let isTarget (t : Can.stmt) : bool =
        match t with
            | LABEL l -> true
            | _ -> false

end




