let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_satisfait (f : formule) (v : valuation) : bool =
  List.for_all (fun c -> evalue c v) f

let _tp_tests = [
  ("evalue", fun () ->
    let v = [|true; false; true|] in
    assert (not (evalue [||] v));
    assert (evalue [|V 0|] v);
    assert (not (evalue [|V 1|] v));
    assert (evalue [|NV 1|] v);
    assert (not (evalue [|NV 0|] v));
    assert (evalue [|V 1; NV 0; V 2|] v);
    assert (not (evalue [|NV 0; V 1; NV 2|] v));
    assert (evalue [|V 1; V 1; NV 1|] v));

  ("random_sat_cas_limites", fun () ->
    Random.init 42;
    assert (random_sat [] 0 1 = Some [||]);
    assert (random_sat [[||]] 1 5 = None);
    assert (random_sat [[|V 0|]; [||]] 1 5 = None);
    match random_sat [[|V 0; NV 0|]] 1 1 with
    | Some v -> assert (Array.length v = 1 && evalue [|V 0; NV 0|] v)
    | None -> assert false);

  ("random_sat_insatisfiable", fun () ->
    Random.init 42;
    let f1 = [[|V 0|]; [|NV 0|]] in
    for _ = 1 to 50 do
      assert (random_sat f1 1 10 = None)
    done;
    let f2 = [[|V 0; V 1|]; [|V 0; NV 1|]; [|NV 0; V 1|]; [|NV 0; NV 1|]] in
    for _ = 1 to 20 do
      assert (random_sat f2 2 20 = None)
    done);

  ("random_sat_satisfiable", fun () ->
    Random.init 42;
    assert (random_sat [[|V 0|]] 1 2 = Some [|true|]);
    assert (random_sat [[|V 0|]; [|NV 1|]] 2 3 = Some [|true; false|]);
    let f_sat = [[|V 0; NV 1|]; [|NV 0; V 1|]; [|V 0|]] in
    begin match random_sat f_sat 2 200 with
      | Some v -> assert (_tp_satisfait f_sat v && v = [|true; true|])
      | None -> assert false
    end;
    let f_unique = [[|V 0|]; [|V 1|]; [|V 2|]] in
    for _ = 1 to 20 do
      match random_sat f_unique 3 1 with
      | Some v -> assert (_tp_satisfait f_unique v)
      | None -> ()
    done);
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
