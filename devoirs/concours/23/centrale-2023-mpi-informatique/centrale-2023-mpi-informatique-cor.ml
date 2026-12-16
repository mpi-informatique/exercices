type arbre =
  | Feuille of int
  | Noeud of arbre * arbre

type graphe = (arbre * arbre list) list

let feuilles a =
  let rec aux acc = function (* aux acc t ajoute les feuilles de t en tête de acc *)
    | Feuille x -> x :: acc
    | Noeud (g, d) -> aux (aux acc d) g
  in
  aux [] a

let degres (g : graphe) = List.map (fun (_, vois) -> List.length vois) g

let rec egaux a b = match a, b with
  | Feuille x, Feuille y -> x = y
  | Noeud (g1, d1), Noeud (g2, d2) -> egaux g1 g2 && egaux d1 d2
  | _ -> false

let rec appartient l a = match l with
  | [] -> false
  | x :: q -> egaux x a || appartient q a

let rec max_etq = function (* max_etq a renvoie la plus grande étiquette de a *)
  | Feuille x -> x
  | Noeud (_, d) -> max_etq d

let noeud a b = if max_etq a < max_etq b then Noeud (a, b) else Noeud (b, a)

let nni a = (* nni a renvoie les voisins NNI autour des branches internes issues de la racine de a *)
  let g = match a with
    | Noeud (Noeud (x, y), z) -> [Noeud (y, Noeud (x, z)); Noeud (x, Noeud (y, z))]
    | _ -> []
  in
  let d = match a with
    | Noeud (x, Noeud (y, z)) -> [Noeud (y, Noeud (x, z)); Noeud (noeud x y, z)]
    | _ -> []
  in
  g @ d

let rec voisinsNNI = function
  | Feuille _ -> []
  | Noeud (g, d) ->
    List.map (fun g' -> Noeud (g', d)) (nni g @ voisinsNNI g)
    @ List.map (fun d' -> Noeud (g, d')) (nni d @ voisinsNNI d)

let rec chenille n =
  if n <= 1 then Feuille 1
  else Noeud (chenille (n - 1), Feuille n)

let rec insere a (g : graphe) = match g with
  | [] -> [(a, [])]
  | (s, l) :: q -> if egaux s a then g else (s, l) :: insere a q

let rec relie (g : graphe) a1 a2 = match g with
  | [] -> []
  | (s, l) :: q when egaux s a1 ->
    (s, if appartient l a2 then l else a2 :: l) :: relie q a1 a2
  | (s, l) :: q when egaux s a2 ->
    (s, if appartient l a1 then l else a1 :: l) :: relie q a1 a2
  | sl :: q -> sl :: relie q a1 a2

let grapheNNI n =
  let rec ajouter_voisins a g = function
    | [] -> g
    | v :: q -> ajouter_voisins a (relie (insere v g) a v) q
  in
  let rec parcours g vus = function
    | [] -> g
    | a :: q when appartient vus a -> parcours g vus q
    | a :: q ->
      let vois = voisinsNNI a in
      let g = ajouter_voisins a (insere a g) vois in
      parcours g (a :: vus) (vois @ q)
  in
  parcours [] [] [chenille n]

module Tests = struct
  let rec est_normalise = function
    | Feuille _ -> true
    | Noeud (g, d) ->
      est_normalise g && est_normalise d
      && List.for_all (fun x -> x < max_etq d) (feuilles g)

  let arbre1 =
    Noeud (Noeud (Feuille 3, Noeud (Noeud (Feuille 1, Feuille 2), Feuille 4)), Feuille 5)

  let arbre2 =
    Noeud (Noeud (Feuille 3, Noeud (Feuille 2, Noeud (Feuille 1, Feuille 4))), Feuille 5)

  let arbre5 =
    Noeud (Noeud (Noeud (Noeud (Feuille 1, Feuille 2), Feuille 3), Feuille 4), Feuille 5)

  let () =
    assert (est_normalise arbre1);
    assert (est_normalise arbre2);
    assert (est_normalise arbre5);
    assert (List.sort compare (feuilles arbre1) = [1; 2; 3; 4; 5]);

    let v1 = voisinsNNI arbre1 in
    assert (List.length v1 = 4);
    assert (List.for_all est_normalise v1);
    assert (appartient v1 arbre2);
    assert (appartient v1 arbre5);

    let g3 = grapheNNI 3 in
    assert (List.length g3 = 1 && degres g3 = [0]);

    let g4 = grapheNNI 4 in
    assert (List.length g4 = 3);
    assert (List.for_all (( = ) 2) (degres g4));

    let g5 = grapheNNI 5 in
    assert (List.length g5 = 15);
    assert (List.for_all (( = ) 4) (degres g5));
    assert (List.for_all (fun (a, vois) ->
      est_normalise a && List.for_all (fun v -> appartient (List.assoc v g5) a) vois
    ) g5);

    (* Vérification des propriétés de Q39 sur G_NNI(5) *)
    let dist depart =
      let rec bfs d vus front =
        if front = [] then vus
        else
          let suivants =
            List.concat_map (fun u -> List.assoc u g5) front
            |> List.filter (fun v -> not (List.mem_assoc v vus))
          in
          let uniques =
            List.fold_left (fun acc v -> if appartient acc v then acc else v :: acc) [] suivants
          in
          bfs (d + 1) (List.map (fun v -> (v, d)) uniques @ vus) uniques
      in
      bfs 1 [(depart, 0)] [depart]
    in
    List.iter (fun (u, vois) ->
      (* 2 triangles contenant u : 2 arêtes dans le voisinage de u *)
      let nb_aretes_vois =
        List.fold_left (fun acc v ->
          acc + List.length (List.filter (fun w -> appartient vois w) (List.assoc v g5))
        ) 0 vois / 2
      in
      assert (nb_aretes_vois = 2);
      (* Répartition des distances : 1 à 0, 4 à 1, 8 à 2, 2 à 3 *)
      let ds = dist u in
      let compte k = List.length (List.filter (fun (_, d) -> d = k) ds) in
      assert (compte 0 = 1 && compte 1 = 4 && compte 2 = 8 && compte 3 = 2)
    ) g5;

    let g6 = grapheNNI 6 in
    assert (List.length g6 = 105);
    assert (List.for_all (( = ) 6) (degres g6))
end
