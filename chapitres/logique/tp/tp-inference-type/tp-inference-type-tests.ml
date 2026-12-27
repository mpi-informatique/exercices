let _tp_echec f =
  try ignore (f ()); false
  with _ -> true

let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_tests = [
  ("dict", fun () ->
    let d0 = creer_dictionnaire () in
    let d1 = inserer "b" 2 (inserer "a" 1 d0) in
    let d2 = inserer "a" 10 d1 in
    assert (trouver "a" d0 = None);
    assert (trouver "a" d1 = Some 1);
    assert (trouver "b" d1 = Some 2);
    assert (trouver "a" d2 = Some 10);
    assert (trouver "a" d1 = Some 1));

  ("typ_expr", fun () ->
    let e1 : expression1 =
      Let ("f", Fun ("x", Int, App (Op "+", Couple (Var "x", Const 1))), App (Var "f", Const 2))
    in
    assert (typ_expr e1 = (Int : typ1));
    let e2 : expression1 =
      Fun ("f", Arrow (Int, Int), Fun ("g", Arrow (Int, Int), Fun ("x", Int, App (Var "f", App (Var "g", Var "x")))))
    in
    assert (typ_expr e2 = (Arrow (Arrow (Int, Int), Arrow (Arrow (Int, Int), Arrow (Int, Int))) : typ1));
    assert (_tp_echec (fun () -> typ_expr (Fun ("x", Int, App (Var "x", Var "x")) : expression1))));

  ("appliquer", fun () ->
    let s = inserer 1 (Int : typ2) (inserer 0 (Tvar 1 : typ2) (creer_dictionnaire ())) in
    assert (appliquer s (Arrow (Tvar 0, Tvar 2)) = Arrow (Int, Tvar 2)));

  ("unification", fun () ->
    let s0 = creer_dictionnaire () in
    let s1 = unification s0 (Arrow (Tvar 0, Int)) (Arrow (Tvar 1, Tvar 2)) in
    assert (match appliquer s1 (Arrow (Tvar 0, Int)) with Arrow (Tvar _, Int) -> true | _ -> false);
    let s2 = unification s0 (Arrow (Tvar 0, Tvar 0)) (Arrow (Int, Tvar 1)) in
    assert (appliquer s2 (Arrow (Tvar 0, Tvar 0)) = Arrow (Int, Int));
    assert (_tp_echec (fun () -> unification s0 (Arrow (Tvar 0, Int)) (Product (Tvar 1, Tvar 2))));
    assert (_tp_echec (fun () -> unification s0 (Tvar 0) (Arrow (Tvar 0, Int)))));

  ("w", fun () ->
    assert (w (Fun ("x", App (Op "+", Couple (Var "x", Var "x")))) = Arrow (Int, Int));
    assert (match w (Fun ("x", App (Var "x", Const 2))) with Arrow (Arrow (Int, Tvar a), Tvar b) -> a = b | _ -> false);
    assert (_tp_echec (fun () -> w (App (Fun ("f", App (Op "+", App (Var "f", Const 1))), Fun ("x", Var "x")))));
    assert (_tp_echec (fun () -> w (Fun ("x", Couple (App (Var "x", Const 1), App (Var "x", Couple (Const 1, Const 2))))))));

  ("w_poly", fun () ->
    let id : expression2 = Fun ("x", Var "x") in
    assert (w (Let ("f", Fun ("x", App (Op "+", Couple (Var "x", Const 1))), App (Var "f", Const 2))) = Int);
    assert (match w (Let ("f", id, App (Var "f", Var "f"))) with Arrow (Tvar a, Tvar b) -> a = b | _ -> false);
    assert (w (Let ("id", id, Couple (App (Var "id", Const 1), App (Var "id", Couple (Const 1, Const 2))))) = Product (Int, Product (Int, Int)));
    assert (_tp_echec (fun () -> w (Fun ("x", Let ("z", Var "x", Couple (App (Var "z", Const 1), App (Var "z", Couple (Const 1, Const 2)))))))));
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
