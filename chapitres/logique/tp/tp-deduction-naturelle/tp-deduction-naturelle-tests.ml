let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_meme_ensemble xs ys =
  List.sort_uniq compare xs = List.sort_uniq compare ys

let _tp_egal_perm xs = function
  | None -> false
  | Some ys -> List.sort compare xs = List.sort compare ys

let _tp_appliquer_regle_ref r s = match r, s.phi with
  | Axiom, _ -> if List.mem s.phi s.gamma then Some [] else None
  | AndIntro, And (f1, f2) -> Some [{s with phi = f1}; {s with phi = f2}]
  | OrIntro1, Or (f1, _) -> Some [{s with phi = f1}]
  | OrIntro2, Or (_, f2) -> Some [{s with phi = f2}]
  | ImpliesIntro, Implies (f1, f2) -> Some [{gamma = f1 :: s.gamma; phi = f2}]
  | NotIntro, Not f -> Some [{gamma = f :: s.gamma; phi = Bot}]
  | ImpliesElim f1, _ -> Some [{s with phi = Implies (f1, s.phi)}; {s with phi = f1}]
  | AndElim1 f2, _ -> Some [{s with phi = And (s.phi, f2)}]
  | AndElim2 f1, _ -> Some [{s with phi = And (f1, s.phi)}]
  | NotElim f, Bot -> Some [{s with phi = Not f}; {s with phi = f}]
  | OrElim (f1, f2), _ ->
      Some [
        {s with phi = Or (f1, f2)};
        {s with gamma = f1 :: s.gamma};
        {s with gamma = f2 :: s.gamma};
      ]
  | _, _ -> None

let rec _tp_verifier_arbre (Noeud (r, s, arbres)) =
  match _tp_appliquer_regle_ref r s with
  | None -> assert false
  | Some premisses ->
      let conclusions = List.map (fun (Noeud (_, c, _)) -> c) arbres in
      assert (List.sort compare conclusions = List.sort compare premisses);
      List.iter _tp_verifier_arbre arbres

let rec _tp_profondeur (Noeud (_, _, arbres)) =
  1 + List.fold_left (fun h a -> max h (_tp_profondeur a)) 0 arbres

let _tp_tests = [
  ("seq", fun () ->
    assert (seq [Var "A"] (Var "B") = parse "A |- B");
    assert (seq [] Bot = { gamma = []; phi = Bot }));

  ("string_of_formule", fun () ->
    assert (string_of_formule Bot = "F");
    assert (string_of_formule (And (Var "A", Not (Var "B"))) = "(A & (! B))");
    assert (string_of_formule (parse "A -> (A | B)").phi = "(A -> (A | B))"));

  ("string_of_sequent", fun () ->
    assert (string_of_sequent (parse "A, A -> B |- B") = "A, (A -> B) |- B");
    assert (string_of_sequent (parse "|- A") = " |- A"));

  ("appliquer_regle", fun () ->
    let a = Var "A" and b = Var "B" and c = Var "C" in
    assert (appliquer_regle Axiom (parse "A |- A") = Some []);
    assert (appliquer_regle Axiom (parse "A |- B") = None);
    assert (_tp_egal_perm [parse "A |- A"; parse "A |- B"]
      (appliquer_regle AndIntro (parse "A |- A & B")));
    assert (_tp_egal_perm [parse "|- A"] (appliquer_regle OrIntro1 (parse "|- A | B")));
    assert (_tp_egal_perm [parse "|- B"] (appliquer_regle OrIntro2 (parse "|- A | B")));
    assert (_tp_egal_perm [parse "A |- B"] (appliquer_regle ImpliesIntro (parse "|- A -> B")));
    assert (_tp_egal_perm [parse "A |- F"] (appliquer_regle NotIntro (parse "|- !A")));
    assert (_tp_egal_perm [parse "A |- A -> B"; parse "A |- A"]
      (appliquer_regle (ImpliesElim a) (parse "A |- B")));
    assert (_tp_egal_perm [parse "|- A & B"] (appliquer_regle (AndElim1 b) (parse "|- A")));
    assert (_tp_egal_perm [parse "|- A & B"] (appliquer_regle (AndElim2 a) (parse "|- B")));
    assert (_tp_egal_perm [parse "A, !A |- !A"; parse "A, !A |- A"]
      (appliquer_regle (NotElim a) (parse "A, !A |- F")));
    assert (_tp_egal_perm [parse "|- A | B"; parse "A |- C"; parse "B |- C"]
      (appliquer_regle (OrElim (a, b)) (parse "|- C")));
    List.iter (fun r -> assert (appliquer_regle r { gamma = []; phi = c } = None))
      [AndIntro; OrIntro1; OrIntro2; ImpliesIntro; NotIntro; NotElim a]);

  ("sous_formules_f", fun () ->
    let a = Var "A" and b = Var "B" and c = Var "C" in
    assert (_tp_meme_ensemble (sous_formules_f (And (a, Or (b, c))))
      [And (a, Or (b, c)); a; Or (b, c); b; c]);
    assert (_tp_meme_ensemble (sous_formules_f (Not a)) [Not a; a]);
    assert (sous_formules_f Bot = [Bot]));

  ("sous_formules_gamma", fun () ->
    let a = Var "A" and b = Var "B" and c = Var "C" and d = Var "D" in
    assert (_tp_meme_ensemble (sous_formules_gamma [And (a, b); Or (c, d)])
      [And (a, b); a; b; Or (c, d); c; d]);
    assert (sous_formules_gamma [] = []));

  ("regles_possibles", fun () ->
    let a = Var "A" and b = Var "B" in
    let r1 = regles_possibles (parse "(A & B) |- A") in
    assert (List.hd r1 = Axiom);
    assert (_tp_meme_ensemble r1 [Axiom; AndElim1 b]);
    let r2 = regles_possibles (parse "(A & A) |- A") in
    assert (List.hd r2 = Axiom);
    assert (_tp_meme_ensemble r2 [Axiom; AndElim1 a; AndElim2 a]);
    let r3 = regles_possibles (parse "A -> B |- B") in
    assert (List.hd r3 = Axiom);
    assert (_tp_meme_ensemble r3 [Axiom; ImpliesElim a]);
    let r4 = regles_possibles (parse "|- A & B") in
    assert (List.hd r4 = Axiom);
    assert (_tp_meme_ensemble r4 [Axiom; AndIntro]));

  ("prouver", fun () ->
    assert (prouver 0 (parse "A |- A") = None);
    assert (prouver 2 (parse "A |- B") = None);
    assert (prouver 2 (parse "F |- A") = None);
    List.iter (fun (d, txt) ->
      let s = parse txt in
      match prouver d s with
      | None -> assert false
      | Some (Noeud (_, concl, _) as arbre) ->
          assert (concl = s);
          assert (_tp_profondeur arbre <= d);
          _tp_verifier_arbre arbre
    ) [
      (1, "A |- A");
      (2, "(A & B) |- A");
      (4, "|- (A & B) -> (B & A)");
      (3, "|- A -> (B -> A)");
    ]);

  ("prouver_min", fun () ->
    assert (prouver_min 0 (parse "A |- A") = None);
    assert (prouver_min (-1) (parse "A |- A") = None);
    assert (prouver_min 2 (parse "A |- B") = None);
    assert (prouver_min 2 (parse "F |- A") = None);
    assert (prouver_min 3 (parse "|- (A & B) -> (B & A)") = None);
    List.iter (fun (txt, hauteur) ->
      let s = parse txt in
      match prouver_min hauteur s with
      | None -> assert false
      | Some (Noeud (_, concl, _) as arbre) ->
          assert (concl = s);
          assert (_tp_profondeur arbre = hauteur);
          _tp_verifier_arbre arbre
    ) [
      ("A |- A", 1);
      ("|- A -> A", 2);
      ("(A & B) |- A", 2);
      ("|- (A & B) -> (B & A)", 4);
      ("|- A -> (B -> A)", 3);
      ("|- ((A -> B) & A) -> B", 4);
      ("|- (A & !A) -> F", 4);
      ("|- (A & (B | C)) -> ((A & B) | (A & C))", 6);
    ]);
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
