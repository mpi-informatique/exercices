type arbre = N of arbre list

let rec aux (N fils) = (* aux t renvoie (a(t), b(t), c(t)), avec b = max_int pour une feuille *)
  match fils with
  | [] -> 1, max_int, 0
  | _ ->
      let a, c, surcout =
        List.fold_left
          (fun (sa, sc, d) f ->
            let af, bf, cf = aux f in
            let m = min af bf in
            sa + min af cf, sc + m, min d (af - m))
          (1, 0, max_int)
          fils
      in
      a, c + surcout, c

let dom_arbre t =
  let a, b, _ = aux t in
  min a b

module Tests = struct
  let rec chemin n =
    if n <= 1 then N []
    else N [chemin (n - 1)]

  let () =
    assert (dom_arbre (N []) = 1);
    assert (dom_arbre (N [N []]) = 1);
    for n = 1 to 9 do
      assert (dom_arbre (chemin n) = (n + 2) / 3)
    done;
    let etoile_centre = N [N []; N []; N []; N []] in
    let etoile_feuille = N [N [N []; N []; N []]] in
    assert (dom_arbre etoile_centre = 1);
    assert (dom_arbre etoile_feuille = 1);
    let double_etoile = N [N []; N []; N [N []; N []]] in
    assert (dom_arbre double_etoile = 2);
    let binaire_complet_h2 = N [N [N []; N []]; N [N []; N []]] in
    assert (dom_arbre binaire_complet_h2 = 2);
    let peigne_p4 = N [N []; N [N []; N [N []; N [N []]]]] in
    assert (dom_arbre peigne_p4 = 4);
    let p3 = chemin 3 in
    assert (dom_arbre (N [p3; p3]) = 3)
end
