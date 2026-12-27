let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_a1 = {
  initial = 0;
  finaux = [1];
  delta = [|[|1; 0|]; [|0; 1|]|];
}

let _tp_a2 = {
  initial = 0;
  finaux = [2];
  delta = [|[|0; 1|]; [|1; 2|]; [|2; 0|]|];
}

let _tp_accepte a u =
  let q = List.fold_left (fun s x -> a.delta.(s).(x)) a.initial u in
  List.mem q a.finaux

let rec _tp_mots_taille n =
  if n = 0 then [[]]
  else
    List.concat_map (fun u -> [0 :: u; 1 :: u]) (_tp_mots_taille (n - 1))

let _tp_mots = List.concat_map _tp_mots_taille [0; 1; 2; 3; 4; 5]

let _tp_tests = [
  ("a1_a2", fun () ->
    assert (a1.initial = 0);
    assert (List.sort compare a1.finaux = [1]);
    assert (a1.delta = [|[|1; 0|]; [|0; 1|]|]);
    assert (a2.initial = 0);
    assert (List.sort compare a2.finaux = [2]);
    assert (a2.delta = [|[|0; 1|]; [|1; 2|]; [|2; 0|]|]));

  ("delta_etoile", fun () ->
    assert (delta_etoile _tp_a1 0 [] = 0);
    assert (delta_etoile _tp_a1 1 [] = 1);
    assert (delta_etoile _tp_a1 0 [0; 1; 0] = 0);
    assert (delta_etoile _tp_a1 0 [0; 1; 1] = 1);
    assert (delta_etoile _tp_a2 0 [1; 0; 1] = 2);
    assert (delta_etoile _tp_a2 1 [1; 1] = 0));

  ("accepte", fun () ->
    assert (not (accepte _tp_a1 []));
    assert (accepte _tp_a1 [0; 1]);
    assert (not (accepte _tp_a1 [0; 0]));
    assert (accepte _tp_a2 [1; 0; 1]);
    assert (not (accepte _tp_a2 [1; 1; 1])));

  ("complementaire", fun () ->
    let c1 = complementaire _tp_a1 in
    let c2 = complementaire _tp_a2 in
    assert (List.for_all (fun u -> _tp_accepte c1 u = not (_tp_accepte _tp_a1 u)) _tp_mots);
    assert (List.for_all (fun u -> _tp_accepte c2 u = not (_tp_accepte _tp_a2 u)) _tp_mots));

  ("accessibles", fun () ->
    assert (List.sort_uniq compare (accessibles _tp_a2) = [0; 1; 2]);
    let avec_inacc = {
      initial = 0;
      finaux = [2];
      delta = [|[|1; 0|]; [|0; 1|]; [|2; 3|]; [|3; 2|]|];
    } in
    assert (List.sort_uniq compare (accessibles avec_inacc) = [0; 1]));

  ("vide", fun () ->
    assert (not (vide _tp_a1));
    assert (vide { _tp_a1 with finaux = [] });
    let inacc_final = {
      initial = 0;
      finaux = [2];
      delta = [|[|1; 0|]; [|0; 1|]; [|2; 2|]|];
    } in
    assert (vide inacc_final));

  ("inter", fun () ->
    let prod = inter _tp_a1 _tp_a2 in
    assert (Array.length prod.delta = 6);
    assert (List.for_all
      (fun u -> _tp_accepte prod u = (_tp_accepte _tp_a1 u && _tp_accepte _tp_a2 u))
      _tp_mots));

  ("inclus", fun () ->
    let a_vide = { _tp_a1 with finaux = [] } in
    let a_tout = { _tp_a1 with finaux = [0; 1] } in
    assert (inclus _tp_a1 _tp_a1);
    assert (not (inclus _tp_a1 _tp_a2));
    assert (inclus a_vide _tp_a1);
    assert (not (inclus _tp_a1 a_vide));
    assert (inclus _tp_a1 a_tout);
    assert (not (inclus a_tout _tp_a1)));

  ("equivalent", fun () ->
    let a1_dup = {
      initial = 0;
      finaux = [1; 3];
      delta = [|[|1; 2|]; [|2; 3|]; [|3; 0|]; [|0; 1|]|];
    } in
    assert (equivalent _tp_a1 _tp_a1);
    assert (equivalent _tp_a1 a1_dup);
    assert (not (equivalent _tp_a1 _tp_a2)));
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
