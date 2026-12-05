type graphe = int list array

let est_sommet (g : graphe) (a : int) : bool =
  ignore (g, a);
  failwith "TODO"

let rec appartient (l : 'a list) (x : 'a) : bool =
  ignore (l, x);
  failwith "TODO"

let rec est_chemin (g : graphe) (l : int list) : bool =
  ignore (g, l);
  failwith "TODO"

let est_chemin_simple_sans_issue (g : graphe) (l : int list) : bool =
  let n = Array.length g in
  let visites = Array.make n false in
  ignore (visites, l);
  failwith "TODO"

let genere_chemins_simples_sans_issue (g : graphe) : int list list =
  let taille = Array.length g in
  let liste_chemins = ref [] in
  let visites = Array.make taille false in
  let chemin_courant_envers = ref [] in
  let rec profondeur s =
    ignore s;
    failwith "TODO"
  in
  for i = 0 to taille - 1 do
    profondeur i
  done;
  !liste_chemins

let g1 : graphe = [|[1; 3]; []; [0; 1; 3]; [1]|]
let g2 : graphe = [|[]; [0]; [0; 3; 1]; [1]|]
