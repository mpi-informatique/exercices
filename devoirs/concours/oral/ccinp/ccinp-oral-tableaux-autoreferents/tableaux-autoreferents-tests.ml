let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_tests = [
  ("somme", fun () ->
    assert (somme [|1; 2; 1; 0|] 0 = 1);
    assert (somme [|1; 2; 1; 0|] 2 = 4);
    assert (somme [|1; 2; 1; 0|] 3 = 4);
    assert (somme [|0; 0; 0|] 2 = 0);
    assert (somme [|5|] 0 = 5));

  ("est_auto", fun () ->
    assert (est_auto [|1; 2; 1; 0|]);
    assert (est_auto [|2; 0; 2; 0|]);
    assert (est_auto [|2; 1; 2; 0; 0|]);
    assert (est_auto [|3; 2; 1; 1; 0; 0; 0|]);
    assert (est_auto [|4; 2; 1; 0; 1; 0; 0; 0|]);
    assert (not (est_auto [|0|]));
    assert (not (est_auto [|1; 1|]));
    assert (not (est_auto [|2; 0; 0|]));
    assert (not (est_auto [|1; 2; 0; 0|]));
    assert (not (est_auto [|4; 0; 0; 0|]));
    assert (not (est_auto [|-1; 2; 1; 0|])));

  ("gen_auto", fun () ->
    for n = 1 to 8 do
      gen_auto n
    done);

  ("gen_auto_elagage", fun () ->
    gen_auto 15);
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
