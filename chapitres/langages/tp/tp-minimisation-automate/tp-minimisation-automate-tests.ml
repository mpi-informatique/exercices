let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_deux_etats = {
  initial = 1;
  finaux = [1];
  delta = [|[|1|]; [|0|]|];
}

let _tp_tests = [
  ("classes_initiales", fun () ->
    assert (classes_initiales exemple = [|0; 0; 0; 0; 0; 1|]);
    assert (classes_initiales _tp_deux_etats = [|0; 1|]);
    assert (classes_initiales { _tp_deux_etats with finaux = [] } = [|0; 0|]);
    assert (classes_initiales { _tp_deux_etats with finaux = [0; 1] } = [|0; 0|]);
    assert (classes_initiales { _tp_deux_etats with finaux = [0] } = [|0; 1|]));

  ("signature", fun () ->
    let p0 = [|0; 0; 0; 0; 0; 1|] in
    assert (signature exemple p0 0 = [0; 0; 0]);
    assert (signature exemple p0 1 = [0; 0; 0]);
    assert (signature exemple p0 2 = [0; 0; 1]);
    assert (signature exemple p0 3 = [0; 0; 1]);
    assert (signature exemple p0 4 = [0; 1; 0]);
    assert (signature exemple p0 5 = [1; 1; 1]));

  ("raffine", fun () ->
    let p0 = [|0; 0; 0; 0; 0; 1|] in
    let p1 = raffine exemple p0 in
    assert (p0 = [|0; 0; 0; 0; 0; 1|]);
    assert (p1 = [|0; 0; 1; 1; 2; 3|]);
    let p2 = raffine exemple p1 in
    assert (p2 = [|0; 1; 2; 2; 3; 4|]);
    assert (raffine exemple p2 = p2));

  ("classes_equivalence", fun () ->
    assert (classes_equivalence exemple = [|0; 1; 2; 2; 3; 4|]);
    assert (classes_equivalence _tp_deux_etats = [|0; 1|]);
    assert (classes_equivalence { _tp_deux_etats with finaux = [] } = [|0; 0|]);
    assert (classes_equivalence { _tp_deux_etats with finaux = [0; 1] } = [|0; 0|]));

  ("quotient", fun () ->
    let q = quotient exemple [|0; 1; 2; 2; 3; 4|] in
    assert (nb_etats q = 5);
    assert (q.initial = 0);
    assert (q.finaux = [4]);
    assert (q.delta = [|[|1; 2|]; [|2; 3|]; [|3; 4|]; [|4; 3|]; [|4; 4|]|]);
    assert (equivalent_jusqua exemple q 10);
    let q_tous = quotient { _tp_deux_etats with finaux = [0; 1] } [|0; 0|] in
    assert (nb_etats q_tous = 1);
    assert (q_tous.finaux = [0]));

  ("minimiser", fun () ->
    let m = minimiser exemple in
    assert (nb_etats m = 5);
    assert (m.initial = 0);
    assert (m.finaux = [4]);
    assert (equivalent_jusqua exemple m 12);
    let m2 = minimiser _tp_deux_etats in
    assert (nb_etats m2 = 2);
    assert (m2.initial = 1);
    assert (equivalent_jusqua _tp_deux_etats m2 6);
    List.iter (fun finaux ->
      let a = { _tp_deux_etats with finaux } in
      let ma = minimiser a in
      assert (nb_etats ma = 1);
      assert (equivalent_jusqua a ma 6)
    ) [[]; [0; 1]]);
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
