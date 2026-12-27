let _tp_run nom f =
  try
    f ();
    Printf.printf "[TEST] PASS %s\n%!" nom;
    true
  with exn ->
    Printf.printf "[TEST] FAIL %s : %s\n%!" nom (Printexc.to_string exn);
    false

let _tp_tests = [
  ("contains_epsilon", fun () ->
    let a = Letter "a" and b = Letter "b" in
    let e = Union (Concat (Star a, Star (Concat (a, b))), Concat (a, a)) in
    assert (contains_epsilon Epsilon);
    assert (not (contains_epsilon a));
    assert (contains_epsilon (Star a));
    assert (contains_epsilon (Union (a, Epsilon)));
    assert (not (contains_epsilon (Union (a, b))));
    assert (contains_epsilon (Concat (Epsilon, Star a)));
    assert (not (contains_epsilon (Concat (a, Star b))));
    assert (not (contains_epsilon (Concat (Star a, b))));
    assert (contains_epsilon e));

  ("compute_D", fun () ->
    let a = Letter "a" and b = Letter "b" in
    let e = Union (Concat (Star a, Star (Concat (a, b))), Concat (a, a)) in
    assert (compute_D Epsilon = []);
    assert (compute_D a = ["a"]);
    assert (compute_D (Union (b, a)) = ["a"; "b"]);
    assert (compute_D (Concat (a, b)) = ["b"]);
    assert (compute_D (Concat (a, Star b)) = ["a"; "b"]);
    assert (compute_D (Concat (a, Epsilon)) = ["a"]);
    assert (compute_D (Star (Concat (a, b))) = ["b"]);
    assert (compute_D e = ["a"; "b"]));

  ("prod", fun () ->
    assert (prod [] ["a"; "b"] = []);
    assert (prod ["a"; "b"] [] = []);
    assert (prod [] [] = []);
    assert (prod ["a"] ["b"] = ["ab"]);
    assert (prod ["a"; "c"; "e"] ["b"; "c"] = ["ab"; "ac"; "cb"; "cc"; "eb"; "ec"]));

  ("compute_F", fun () ->
    let a = Letter "a" and b = Letter "b" in
    let e = Union (Concat (Star a, Star (Concat (a, b))), Concat (a, a)) in
    assert (compute_F Epsilon = []);
    assert (compute_F a = []);
    assert (compute_F (Concat (a, b)) = ["ab"]);
    assert (compute_F (Concat (Star a, b)) = ["aa"; "ab"]);
    assert (compute_F (Star (Concat (a, b))) = ["ab"; "ba"]);
    assert (compute_F (Star (Union (a, b))) = ["aa"; "ab"; "ba"; "bb"]);
    assert (compute_F e = ["aa"; "ab"; "ba"]));
]

let () =
  let ok = List.fold_left (fun acc (nom, f) -> _tp_run nom f && acc) true _tp_tests in
  if not ok then exit 1
