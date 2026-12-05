type graphe = int list array

let est_sommet (g : graphe) (a : int) : bool =
  0 <= a && a < Array.length g

let rec appartient (liste : 'a list) (a : 'a) : bool =
  match liste with
  | [] -> false
  | b :: suite -> b = a || appartient suite a

let rec est_chemin (g : graphe) (liste : int list) : bool =
  match liste with
  | [] -> true
  | [a] -> est_sommet g a
  | a :: b :: suite -> appartient g.(a) b && est_chemin g (b :: suite)

let est_chemin_simple_sans_issue (g : graphe) (liste : int list) : bool =
  let n = Array.length g in
  let visites = Array.make n false in
  let rec test_aux liste =
    match liste with
    | [] -> false
    | [a] -> [] = List.filter (fun x -> not visites.(x)) g.(a)
    | a :: b :: suite ->
      visites.(a) <- true;
      appartient g.(a) b && not visites.(b) && test_aux (b :: suite)
  in
  test_aux liste

let genere_chemins_simples_sans_issue (g : graphe) : int list list =
  let taille = Array.length g in
  let liste_chemins = ref [] in
  let visites = Array.make taille false in
  let chemin_courant_envers = ref [] in
  let rec profondeur s =
    if not visites.(s) then begin
      visites.(s) <- true;
      chemin_courant_envers := s :: !chemin_courant_envers;
      let voisins_libres = List.filter (fun x -> not visites.(x)) g.(s) in
      if voisins_libres = [] then
        liste_chemins := List.rev !chemin_courant_envers :: !liste_chemins
      else
        List.iter profondeur voisins_libres;
      visites.(s) <- false;
      chemin_courant_envers := List.tl !chemin_courant_envers
    end
  in
  for i = 0 to taille - 1 do
    profondeur i
  done;
  !liste_chemins

let g1 : graphe = [|[1; 3]; []; [0; 1; 3]; [1]|]
let g2 : graphe = [|[]; [0]; [0; 3; 1]; [1]|]
let liste1 = genere_chemins_simples_sans_issue g1
let liste2 = genere_chemins_simples_sans_issue g2

module Tests = struct
  let () =
    assert (est_sommet g1 0);
    assert (not (est_sommet g1 (-1)));
    assert (not (est_sommet g1 4));
    assert (appartient [1; 3; 5] 3);
    assert (not (appartient [1; 3; 5] 2));
    assert (est_chemin g1 []);
    assert (est_chemin g1 [2; 0; 3; 1]);
    assert (not (est_chemin g1 [1; 0]));
    assert (not (est_chemin_simple_sans_issue g1 []));
    assert (est_chemin_simple_sans_issue g1 [2; 0; 3; 1]);
    assert (not (est_chemin_simple_sans_issue g1 [2; 0; 3]));
    assert (List.for_all (est_chemin_simple_sans_issue g1) liste1);
    assert (List.for_all (est_chemin_simple_sans_issue g2) liste2);
    assert (List.length liste1 = 8);
    assert (List.length liste2 = 6)
end
