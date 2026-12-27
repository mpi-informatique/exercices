type litteral =
  | V of int
  | NV of int

type clause = litteral array
type formule = clause list
type valuation = bool array

let indice = function V i | NV i -> i

let initialise (n : int) : valuation =
  Array.init n (fun _ -> Random.int 2 = 0)

let evalue (c : clause) (v : valuation) : bool =
  let sat = ref false in
  let i = ref 0 in
  let m = Array.length c in
  while not !sat && !i < m do
    sat := (match c.(!i) with V x -> v.(x) | NV x -> not v.(x));
    incr i
  done;
  !sat

let random_sat (f : formule) (n : int) (k : int) : valuation option =
  assert (k >= 1);
  let v = initialise n in
  let rec test (g : formule) (restant : int) : valuation option =
    match g with
    | [] -> Some v
    | c :: cs ->
      if evalue c v then
        test cs restant
      else if Array.length c = 0 || restant <= 1 then
        None
      else begin
        let i = Random.int (Array.length c) in
        let x = indice c.(i) in
        v.(x) <- not v.(x);
        test f (restant - 1) (* reprendre depuis f : modifier v.(x) peut falsifier une clause antérieure *)
      end
  in
  test f k

let nb_clauses_satisfaites (f : formule) (v : valuation) : int =
  List.fold_left (fun acc c -> if evalue c v then acc + 1 else acc) 0 f

let max_sat (f : formule) (n : int) (k : int) : valuation * int =
  assert (k >= 1);
  let meilleure = ref (initialise n) in
  let meilleur_score = ref (nb_clauses_satisfaites f !meilleure) in
  for _ = 2 to k do
    let v = initialise n in
    let score = nb_clauses_satisfaites f v in
    if score > !meilleur_score then begin
      meilleure := v;
      meilleur_score := score
    end
  done;
  (!meilleure, !meilleur_score)

module Tests = struct
  let satisfait (f : formule) (v : valuation) : bool =
    List.for_all (fun c -> evalue c v) f

  let () =
    Random.init 42;
    (* 1. Formule vide (tautologie) *)
    assert (random_sat [] 0 1 = Some [||]);
    (* 2. Formule contenant une clause vide (insatisfiable) *)
    assert (random_sat [[||]] 1 5 = None);
    (* 3. Formule satisfiable simple : (v0 ou ¬v1) et (¬v0 ou v1) et v0 *)
    let f_sat = [[|V 0; NV 1|]; [|NV 0; V 1|]; [|V 0|]] in
    begin match random_sat f_sat 2 50 with
      | Some v -> assert (satisfait f_sat v && v = [|true; true|])
      | None -> assert false
    end;
    (* 4. Formule insatisfiable : v0 et ¬v0 (démasque le bug test g au lieu de test f) *)
    let f_unsat = [[|V 0|]; [|NV 0|]] in
    for _ = 1 to 20 do
      assert (random_sat f_unsat 1 10 = None)
    done;
    (* 5. Cas limite k = 1 sur formule à clauses multiples *)
    let f_unique = [[|V 0|]; [|V 1|]; [|V 2|]] in
    begin match random_sat f_unique 3 1 with
      | Some v -> assert (satisfait f_unique v)
      | None -> ()
    end;
    (* MAX-SAT sur formule insatisfiable à 3 clauses dont au plus 2 satisfiables *)
    let f_max = [[|V 0|]; [|NV 0|]; [|V 0; V 1|]] in
    let v_best, score = max_sat f_max 2 20 in
    assert (score = nb_clauses_satisfaites f_max v_best);
    assert (score = 2)
end
