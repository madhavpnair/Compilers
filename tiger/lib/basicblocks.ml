
module type INST = sig
  type t 
  val isJumpLike : t -> bool
  val isTarget   : t -> bool
end


module BasicBlocks (I : INST) = struct
  type block = I.t list

  (*this is a helper function to emit a block *)
  let emit current_block finished_blocks = 
    match current_block with
    | [] -> finished_blocks
    | _  -> current_block :: finished_blocks

  type inst_category = 
    | Ordinary
    | Target  
    | Jump   
    | Both

  let basicBlocks (ins : I.t list) : block list =
    
    let categorize i =
      match I.isTarget i, I.isJumpLike i with
      | false, false -> Ordinary
      | true,  false -> Target
      | false, true  -> Jump
      | true,  true  -> Both

    in

    (* do in reverse order using List.fold_right *)
    let build_blocks instruction (current_block, completed_blocks) =
      
      match categorize instruction with
      
      | Ordinary -> (instruction :: current_block, completed_blocks)
          
      | Jump ->  ([instruction], emit current_block completed_blocks)
          
      | Target -> 
          ([], emit (instruction :: current_block) completed_blocks)
          
      (*this should be a single block*)
      | Both ->  ([], [instruction] :: emit current_block completed_blocks)

    in
    (*build_blocks is the function, ins is the list of instructions and two empty lists for current_block and completed_block as accumulator*)
    let (leftover_block, finished) = List.fold_right build_blocks ins ([], []) in  
    emit leftover_block finished

end


