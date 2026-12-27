type arbre =
  | V
  | N of arbre * int * arbre

let feuille = N (V, -1, V)
let droit = N (V, -1, feuille)
let gauche = N (feuille, -1, V)

let ex_a = N (
  N (droit, -1, V),
  -1,
  N (feuille, -1, gauche)
)

let ex_c = N (
  N (feuille, -1, gauche),
  -1,
  N (V, -1, gauche)
)

let rec parcours_prefixe (a : arbre) : int list =
  match a with
  | V -> []
  | N (g, x, d) -> x :: parcours_prefixe g @ parcours_prefixe d

let etiquette (a : arbre) : arbre =
  let rec aux a k = match a with
    | V -> (V, k)
    | N (g, _, d) ->
      let g', k1 = aux g k in
      let d', k2 = aux d (k1 + 1) in
      (N (g', k1, d'), k2)
  in
  fst (aux a 0)

let trier (l : int list) : int list =
  let rec aux entree pile sortie = match entree, pile with
    | [], [] -> sortie
    | [], p :: ps -> aux [] ps (p :: sortie)
    | x :: xs, p :: ps when x > p -> aux entree ps (p :: sortie)
    | x :: xs, _ -> aux xs (x :: pile) sortie
  in
  aux l [] []

module Tests = struct
  let () =
    let p_a = parcours_prefixe (etiquette ex_a) in
    assert (p_a = [3; 2; 0; 1; 5; 4; 7; 6]);
    assert (trier p_a = [7; 6; 5; 4; 3; 2; 1; 0]);
    let p_c = parcours_prefixe (etiquette ex_c) in
    assert (p_c = [4; 1; 0; 3; 2; 5; 7; 6]);
    assert (trier p_c = [7; 6; 5; 4; 3; 2; 1; 0]);
    (* Permutation contenant le motif 2-3-1 : [1; 2; 0] non triable *)
    assert (trier [1; 2; 0] <> [2; 1; 0]);
    assert (trier [] = []);
    assert (trier [0] = [0])
end
