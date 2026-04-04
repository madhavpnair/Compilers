
open Tree
open Temp.Temp

let rec canonize_expr (e : IR.eexpr) : Can.eexpr =
    match e with
        | IR.CONST i  -> ([], Can.CONST i)
        | IR.NAME lbl -> ([], Can.NAME lbl)
        | IR.TEMP t   -> ([], Can.TEMP t)
        | IR.BINOP (op, e1, e2) -> let (s1, ce1) = canonize_expr e1 in
                                   let (s2, ce2) = canonize_expr e2 in
                                   (s1 @ s2, Can.BINOP (op, ce1, ce2))

        | IR.MEM e -> let (s, ce) = canonize_expr e in
                      (s, Can.MEM ce)

        | IR.CALL (e, elst)  -> 
                      let (se, ce) = canonize_expr e in
                      let carg = List.map canonize_expr elst in
                      let sarg = List.concat (List.map fst carg) in
                      let earg = List.map snd carg in
                      let t = fresh() in
                      let call_stmt = Can.MOVE(Can.TEMP t, Can.CALL (ce, earg)) in
                      (se @ sarg @ [call_stmt], Can.TEMP t)

        | IR.ESEQ (s, e) ->
                      let cst = canonize_stmt s in
                      let (st ,ce) = canonize_expr e in
                      (cst @ st, ce)

                               
                                
        





