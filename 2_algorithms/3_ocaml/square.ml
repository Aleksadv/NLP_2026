let rec read acc = match input_line stdin with
  | s -> read (String.trim s :: acc)
  | exception End_of_file -> Array.of_list (List.rev acc)
let a = read []
let n = if Array.length a = 0 then 0 else String.length a.(0)
let dp = Array.make_matrix (Array.length a + 1) (n+1) 0
let best = ref (0,0,0)
let () = Array.iteri (fun r row ->
  if String.length row <> n then failwith "unequal row lengths";
  String.iteri (fun c ch ->
    let k = match ch with
    | '0' -> 0
    | '1' -> 1 + min dp.(r).(c) (min dp.(r).(c+1) dp.(r+1).(c))
    | _ -> failwith "expected 0 or 1" in
    dp.(r+1).(c+1) <- k;
    let old,_,_ = !best in
    if k > old then best := (k,r-k+2,c-k+2)) row) a;
  let k,r,c = !best in
  if k=0 then print_endline "side=0"
  else Printf.printf "side=%d row=%d col=%d\n" k r c
