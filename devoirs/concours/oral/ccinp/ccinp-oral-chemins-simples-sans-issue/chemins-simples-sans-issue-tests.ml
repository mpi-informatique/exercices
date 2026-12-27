let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_trier l = List.sort compare l

let _tp_tests = [
  ("est_sommet", fun () ->
    assert (est_sommet g1 0);
    assert (est_sommet g1 3);
    assert (not (est_sommet g1 (-1)));
    assert (not (est_sommet g1 4));
    assert (not (est_sommet [||] 0)));

  ("appartient", fun () ->
    assert (appartient [1; 3; 5] 1);
    assert (appartient [1; 3; 5] 3);
    assert (appartient [1; 3; 5] 5);
    assert (not (appartient [1; 3; 5] 2));
    assert (not (appartient [] 0));
    assert (appartient ["a"; "b"] "b");
    assert (not (appartient ["a"; "b"] "c")));

  ("est_chemin", fun () ->
    assert (est_chemin g1 []);
    assert (est_chemin g1 [0]);
    assert (est_chemin g1 [2; 0; 3; 1]);
    assert (est_chemin g2 [2; 3; 1; 0]);
    assert (not (est_chemin g1 [1; 0]));
    assert (not (est_chemin g1 [0; 2]));
    let cycle : graphe = [|[1]; [0]|] in
    assert (est_chemin cycle [0; 1; 0]));

  ("est_chemin_simple_sans_issue", fun () ->
    assert (not (est_chemin_simple_sans_issue g1 []));
    assert (est_chemin_simple_sans_issue g1 [1]);
    assert (est_chemin_simple_sans_issue g1 [2; 0; 3; 1]);
    assert (est_chemin_simple_sans_issue g2 [2; 3; 1; 0]);
    assert (not (est_chemin_simple_sans_issue g1 [2; 0; 3]));
    assert (not (est_chemin_simple_sans_issue g1 [1; 0]));
    let cycle : graphe = [|[1]; [2]; [1]|] in
    assert (est_chemin_simple_sans_issue cycle [0; 1; 2]);
    assert (est_chemin_simple_sans_issue cycle [1; 2]);
    assert (not (est_chemin_simple_sans_issue cycle [0; 1]));
    assert (not (est_chemin_simple_sans_issue cycle [0; 1; 2; 1]));
    assert (not (est_chemin_simple_sans_issue cycle [1; 2; 1])));

  ("genere_chemins_simples_sans_issue", fun () ->
    let attendu_g1 = [
      [0; 1]; [0; 3; 1]; [1];
      [2; 0; 1]; [2; 0; 3; 1]; [2; 1]; [2; 3; 1];
      [3; 1];
    ] in
    let attendu_g2 = [
      [0]; [1; 0];
      [2; 0]; [2; 1; 0]; [2; 3; 1; 0];
      [3; 1; 0];
    ] in
    assert (_tp_trier (genere_chemins_simples_sans_issue g1) = _tp_trier attendu_g1);
    assert (_tp_trier (genere_chemins_simples_sans_issue g2) = _tp_trier attendu_g2);
    assert (genere_chemins_simples_sans_issue [||] = []);
    assert (_tp_trier (genere_chemins_simples_sans_issue [|[]; []|]) = [[0]; [1]]);
    assert (_tp_trier (genere_chemins_simples_sans_issue [|[1]; [0]|]) = [[0; 1]; [1; 0]]));
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
