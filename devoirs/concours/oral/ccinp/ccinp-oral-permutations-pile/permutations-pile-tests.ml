let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_tests = [
  ("parcours_prefixe", fun () ->
    assert (parcours_prefixe V = []);
    assert (parcours_prefixe (N (V, 42, V)) = [42]);
    assert (parcours_prefixe (N (N (V, 1, V), 0, N (V, 2, V))) = [0; 1; 2]);
    let ex_b =
      N (
        N (N (V, 0, N (V, 1, V)), 2, V),
        3,
        N (N (V, 4, V), 5, N (N (V, 6, V), 7, V))
      )
    in
    assert (parcours_prefixe ex_b = [3; 2; 0; 1; 5; 4; 7; 6]));

  ("etiquette", fun () ->
    assert (etiquette V = V);
    assert (etiquette feuille = N (V, 0, V));
    assert (etiquette gauche = N (N (V, 0, V), 1, V));
    assert (etiquette droit = N (V, 0, N (V, 1, V)));
    let ex_b =
      N (
        N (N (V, 0, N (V, 1, V)), 2, V),
        3,
        N (N (V, 4, V), 5, N (N (V, 6, V), 7, V))
      )
    in
    assert (etiquette ex_a = ex_b);
    assert (parcours_prefixe (etiquette ex_a) = [3; 2; 0; 1; 5; 4; 7; 6]);
    assert (parcours_prefixe (etiquette ex_c) = [4; 1; 0; 3; 2; 5; 7; 6]));

  ("trier", fun () ->
    assert (trier [] = []);
    assert (trier [0] = [0]);
    assert (trier [0; 1; 2] = [2; 1; 0]);
    assert (trier [2; 1; 0] = [2; 1; 0]);
    assert (trier [3; 2; 0; 1; 5; 4; 7; 6] = [7; 6; 5; 4; 3; 2; 1; 0]);
    assert (trier [4; 1; 0; 3; 2; 5; 7; 6] = [7; 6; 5; 4; 3; 2; 1; 0]);
    assert (trier [1; 2; 0] <> [2; 1; 0]));
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
