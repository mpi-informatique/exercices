let somme (t : int array) (i : int) : int =
  let s = ref 0 in
  for k = 0 to i do
    s := !s + t.(k)
  done;
  !s

let est_auto (t : int array) : bool =
  let n = Array.length t in
  let occ = Array.make n 0 in
  let valide = ref true in
  for i = 0 to n - 1 do
    if 0 <= t.(i) && t.(i) < n then occ.(t.(i)) <- occ.(t.(i)) + 1
    else valide := false
  done;
  !valide && occ = t

let affiche (t : int array) : unit =
  print_string "[|";
  Array.iteri (fun i x ->
    print_int x;
    if i < Array.length t - 1 then print_string "; "
  ) t;
  print_string "|]\n"

exception Echec

let gen_auto_liste (n : int) : int array list =
  let t = Array.make n (-1) in
  let occ = Array.make n 0 in (* occ.(v) = nombre d'occurrences de v dans t.(0..i) *)
  let solutions = ref [] in
  let rec remplir_a_partir_de i =
    if i = n then begin
      if est_auto t then solutions := Array.copy t :: !solutions
      else raise Echec
    end else
      for k = 0 to n - 1 do
        t.(i) <- k;
        occ.(k) <- occ.(k) + 1;
        begin
          try
            (* Q4 : la somme partielle ne doit pas dépasser n *)
            let s = somme t i in
            if s > n then raise Echec;
            (* Q5 : aucune valeur déjà décidée 0..i ne doit dépasser son quota *)
            if occ.(i) > t.(i) || (k <= i && occ.(k) > t.(k)) then raise Echec;
            (* Q6 : nombre de cases restantes devant recevoir une valeur non nulle *)
            let zeros_restants = t.(0) - occ.(0) in
            let cases_restantes = n - 1 - i in
            let non_nuls_restants = cases_restantes - zeros_restants in
            if zeros_restants < 0 || non_nuls_restants < 0 || s + non_nuls_restants > n then
              raise Echec;
            remplir_a_partir_de (i + 1)
          with Echec -> ()
        end;
        occ.(k) <- occ.(k) - 1
      done
  in
  remplir_a_partir_de 0;
  List.rev !solutions

let gen_auto (n : int) : unit =
  List.iter affiche (gen_auto_liste n)

let construire_auto (n : int) : int array =
  assert (n >= 7);
  let t = Array.make n 0 in
  t.(0) <- n - 4;
  t.(1) <- 2;
  t.(2) <- 1;
  t.(n - 4) <- 1;
  t

module Tests = struct
  let () =
    assert (somme [|1; 2; 1; 0|] 0 = 1);
    assert (somme [|1; 2; 1; 0|] 2 = 4);
    assert (est_auto [|1; 2; 1; 0|]);
    assert (est_auto [|2; 0; 2; 0|]);
    assert (not (est_auto [|1; 2; 0; 0|]));
    assert (not (est_auto [|4; 0; 0; 0|]));
    assert (gen_auto_liste 1 = []);
    assert (gen_auto_liste 2 = []);
    assert (gen_auto_liste 3 = []);
    assert (gen_auto_liste 4 = [[|1; 2; 1; 0|]; [|2; 0; 2; 0|]]);
    assert (gen_auto_liste 5 = [[|2; 1; 2; 0; 0|]]);
    assert (gen_auto_liste 6 = []);
    assert (gen_auto_liste 7 = [construire_auto 7]);
    assert (gen_auto_liste 8 = [construire_auto 8]);
    assert (gen_auto_liste 15 = [construire_auto 15]);
    assert (gen_auto_liste 30 = [construire_auto 30]);
    for n = 7 to 40 do
      assert (est_auto (construire_auto n))
    done
end
