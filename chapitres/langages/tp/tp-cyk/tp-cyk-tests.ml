let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_g0 = {
  n_variables = 5;
  regles1 = [(0, 'b'); (1, 'a'); (2, 'b'); (4, 'a')];
  regles2 = [(0, 1, 2); (0, 2, 1); (0, 3, 1); (1, 1, 4); (3, 1, 2)];
  epsilon = false;
}

(* Grammaire de a^n b^n (n >= 1) en FNC : S -> AB | AC, C -> SB, A -> a, B -> b *)
let _tp_g_anbn = {
  n_variables = 4;
  regles1 = [(1, 'a'); (2, 'b')];
  regles2 = [(0, 1, 2); (0, 1, 3); (3, 0, 2)];
  epsilon = false;
}

let _tp_racine = function
  | Vide -> 0
  | Un (i, _) | Deux (i, _, _) -> i

let rec _tp_verifier_arbre g = function
  | Vide -> assert g.epsilon; ""
  | Un (i, a) ->
      assert (List.mem (i, a) g.regles1);
      String.make 1 a
  | Deux (i, gauche, droite) ->
      assert (List.mem (i, _tp_racine gauche, _tp_racine droite) g.regles2);
      _tp_verifier_arbre g gauche ^ _tp_verifier_arbre g droite

let _tp_tests = [
  ("g0", fun () ->
    assert (g0.n_variables = 5);
    assert (not g0.epsilon);
    assert (List.sort compare g0.regles1 = List.sort compare _tp_g0.regles1);
    assert (List.sort compare g0.regles2 = List.sort compare _tp_g0.regles2));

  ("init", fun () ->
    let t = init _tp_g0 "aba" in
    assert (Array.length t = 4);
    assert (Array.length t.(1) = 3);
    assert (t.(1).(0) = [|false; true; false; false; true|]);
    assert (t.(1).(1) = [|true; false; true; false; false|]);
    assert (t.(1).(2) = [|false; true; false; false; true|]);
    t.(2).(0).(0) <- true;
    assert (not t.(1).(0).(0));
    assert (not t.(2).(1).(0)));

  ("cyk", fun () ->
    assert (not (cyk _tp_g0 ""));
    assert (not (cyk _tp_g0 "a"));
    assert (cyk _tp_g0 "b");
    assert (cyk _tp_g0 "aab");
    assert (not (cyk _tp_g0 "aabb"));
    assert (cyk _tp_g0 "abaa");
    assert (not (cyk _tp_g0 "aababa"));
    assert (not (cyk _tp_g0 "aaa"));
    assert (cyk { _tp_g0 with epsilon = true } "");
    assert (cyk _tp_g_anbn "ab");
    assert (cyk _tp_g_anbn "aabb");
    assert (cyk _tp_g_anbn "aaabbb");
    assert (not (cyk _tp_g_anbn "aab"));
    assert (not (cyk _tp_g_anbn "abba")));

  ("arbre_derivation", fun () ->
    assert (arbre_derivation _tp_g0 "" = None);
    assert (arbre_derivation { _tp_g0 with epsilon = true } "" = Some Vide);
    assert (arbre_derivation _tp_g0 "aabb" = None);
    assert (arbre_derivation _tp_g0 "aaa" = None);
    List.iter (fun u ->
      match arbre_derivation _tp_g0 u with
      | None -> assert false
      | Some a ->
          assert (_tp_racine a = 0);
          assert (_tp_verifier_arbre _tp_g0 a = u)
    ) ["b"; "aab"; "abaa"];
    match arbre_derivation _tp_g_anbn "aabb" with
    | None -> assert false
    | Some a ->
        assert (_tp_racine a = 0);
        assert (_tp_verifier_arbre _tp_g_anbn a = "aabb"));
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
