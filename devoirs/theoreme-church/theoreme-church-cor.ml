type dir = G | D (* gauche, droite *)

type zipper = {
  g : int list; (* gauche *)
  c : int; (* symbole courant *)
  d : int list; (* droite *)
}

type machine = {
  nb_q : int; (* nombre d'états *)
  nb_s : int; (* nombre de symboles *)
  delta : int -> int -> (int * int * dir) option;
}

type config = {
  etat : int;
  ruban : zipper;
}

let blanc = 0

let init = function
  | [] -> { g = []; c = blanc; d = [] }
  | a :: r -> { g = []; c = a; d = r }

let deplacer dir z = match dir with
  | D -> (match z.d with (* il faut parenthéser les matchs imbriqués *)
    | [] -> { g = z.c :: z.g; c = blanc; d = [] }
    | x :: r -> { g = z.c :: z.g; c = x; d = r })
  | G -> (match z.g with
    | [] -> { g = []; c = blanc; d = z.c :: z.d }
    | x :: l -> { g = l; c = x; d = z.c :: z.d })

let etape m c = match m.delta c.etat c.ruban.c with
  | None -> None
  | Some (q', b, d) ->
    let z' = deplacer d { c.ruban with c = b } in
    Some { etat = q'; ruban = z' }

let exec m k entree =
  let rec aux n c = match etape m c with
    | None -> true
    | Some c' -> if n = 0 then false else aux (n - 1) c'
  in
  aux k { etat = 0; ruban = init entree }

let exec_fold m k entree =
  let c0 = Some { etat = 0; ruban = init entree } in
  List.fold_left (fun c _ -> Option.bind c (etape m)) c0 (List.init (k + 1) ignore) = None

type terme =
  | V of string
  | E
  | A of int * terme

type formule =
  | C of int * int * terme * terme
  | H
  | I of formule * formule
  | P of string * formule

let rec terme_de_liste u = match u with
  | [] -> E
  | a :: q -> A (a, terme_de_liste q)

let rec contient x t = match t with
  | V y -> y = x
  | E -> false
  | A (_, t') -> contient x t'

let rec est_libre x f = match f with
  | C (_, _, t1, t2) -> contient x t1 || contient x t2
  | H -> false
  | I (f1, f2) -> est_libre x f1 || est_libre x f2
  | P (y, f') -> y <> x && est_libre x f'

let rec subst_terme x s t = match t with
  | V y -> if y = x then s else t
  | E -> E
  | A (a, t') -> A (a, subst_terme x s t')

let axiomes_droite m q a q' b =
  let g = V "g" and d = V "d" in
  let bord = P ("g", I (C (q, a, g, E), C (q', blanc, A (b, g), E))) in
  bord :: List.init m.nb_s (fun e ->
    P ("g", P ("d", I (C (q, a, g, A (e, d)), C (q', e, A (b, g), d)))))

let axiomes m entree =
  let z0 = init entree in
  let f0 = C (0, z0.c, E, terme_de_liste z0.d) in
  let res = ref [f0] in
  let g = V "g" and d = V "d" in
  let ajout f = res := f :: !res in
  for q = 0 to m.nb_q - 1 do
    for a = 0 to m.nb_s - 1 do
      match m.delta q a with
      | None ->
        ajout (P ("g", P ("d", I (C (q, a, g, d), H))))
      | Some (q', b, D) ->
        res := axiomes_droite m q a q' b @ !res
      | Some (q', b, G) ->
        ajout (P ("d", I (C (q, a, E, d), C (q', blanc, E, A (b, d)))));
        for e = 0 to m.nb_s - 1 do
          ajout (P ("g", P ("d", I (C (q, a, A (e, g), d), C (q', e, g, A (b, d))))))
        done
    done
  done;
  !res

module Tests = struct
  (* Machine M1 : incrémentation binaire. Symboles : 0 = blanc, 1 = '0', 2 = '1'. *)
  let m1 =
    let delta q a = match (q, a) with
      | 0, 1 -> Some (0, 1, D)
      | 0, 2 -> Some (0, 2, D)
      | 0, 0 -> Some (1, 0, G)
      | 1, 2 -> Some (1, 1, G)
      | 1, 1 -> Some (2, 2, D)
      | 1, 0 -> Some (2, 2, D)
      | _ -> None
    in
    { nb_q = 3; nb_s = 3; delta }

  (* Machine M2 : complément à deux, avec les mêmes symboles. *)
  let m2 =
    let delta q a = match (q, a) with
      | 0, 1 -> Some (0, 2, D)
      | 0, 2 -> Some (0, 1, D)
      | 0, 0 -> Some (1, 0, G)
      | 1, 2 -> Some (1, 1, G)
      | 1, 1 -> Some (2, 2, D)
      | _ -> None
    in
    { nb_q = 3; nb_s = 3; delta }

  let ruban_reduit z =
    let rec epurer = function
      | x :: r when x = blanc -> epurer r
      | l -> l
    in
    let g = List.rev (epurer (List.rev z.g)) in
    let d = List.rev (epurer (List.rev z.d)) in
    let complet = List.rev g @ (z.c :: d) in
    List.rev (epurer (List.rev (epurer complet)))

  let executer_config m k entree =
    let rec boucle n c =
      if n = 0 then c
      else
        match etape m c with
        | None -> c
        | Some c' -> boucle (n - 1) c'
    in
    boucle k { etat = 0; ruban = init entree }

  let () =
    (* Tests M1 : incrémentation binaire *)
    assert (not (exec m1 5 [2; 2]));
    assert (exec m1 6 [2; 2]);
    assert (not (exec_fold m1 5 [2; 2]));
    assert (exec_fold m1 6 [2; 2]);
    let c11 = executer_config m1 20 [2; 2] in
    assert (c11.etat = 2);
    assert (ruban_reduit c11.ruban = [2; 1; 1]);
    let c101 = executer_config m1 20 [2; 1; 2] in
    assert (c101.etat = 2);
    assert (ruban_reduit c101.ruban = [2; 2; 1]);
    let c0 = executer_config m1 20 [1] in
    assert (ruban_reduit c0.ruban = [2]);
    let cvide = executer_config m1 20 [] in
    assert (ruban_reduit cvide.ruban = [2]);

    (* Tests M2 : complément à deux *)
    let test_m2 entree attendu =
      assert (exec m2 50 entree);
      let c = executer_config m2 50 entree in
      assert (ruban_reduit c.ruban = attendu)
    in
    test_m2 [1; 1; 1; 1] [1; 1; 1; 1];
    test_m2 [1; 2; 1; 1] [2; 2; 1; 1];
    test_m2 [2; 1; 1; 1] [2; 1; 1; 1];
    test_m2 [1; 1; 1; 2] [2; 2; 2; 2];
    test_m2 [2; 2; 2; 2] [1; 1; 1; 2];

    (* Tests termes, variables libres, substitution et nombre d'axiomes *)
    assert (terme_de_liste [] = E);
    assert (terme_de_liste [0; 1] = A (0, A (1, E)));
    assert (contient "g" (A (1, V "g")));
    assert (not (contient "d" (A (1, V "g"))));
    let phi = P ("g", I (C (0, 0, V "g", A (1, V "d")), C (1, 1, A (0, V "g"), V "d"))) in
    assert (est_libre "d" phi);
    assert (not (est_libre "g" phi));
    assert (not (est_libre "x" H));
    assert (subst_terme "d" (A (0, E)) (A (1, V "d")) = A (1, A (0, E)));
    assert (subst_terme "g" (A (0, E)) (A (1, V "d")) = A (1, V "d"));

    let nb_attendu m =
      let t = ref 0 in
      for q = 0 to m.nb_q - 1 do
        for a = 0 to m.nb_s - 1 do
          if m.delta q a <> None then incr t
        done
      done;
      1 + m.nb_q * m.nb_s + !t * m.nb_s
    in
    assert (List.length (axiomes m1 [2; 2]) = nb_attendu m1);
    assert (List.length (axiomes m2 [1; 2]) = nb_attendu m2);
    assert (List.mem (P ("g", I (C (0, 1, V "g", E), C (0, blanc, A (1, V "g"), E)))) (axiomes_droite m1 0 1 0 1));
    assert (List.mem (P ("d", I (C (1, 2, E, V "d"), C (1, blanc, E, A (1, V "d"))))) (axiomes m2 [1; 2]))
end
