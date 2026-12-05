type regexp =
  | Epsilon
  | Letter of string
  | Union of regexp * regexp
  | Concat of regexp * regexp
  | Star of regexp

let rec union (l1 : string list) (l2 : string list) : string list =
  match l1, l2 with
  | [], l | l, [] -> l
  | x :: q1, y :: q2 ->
    if x < y then x :: union q1 l2
    else if x > y then y :: union l1 q2
    else x :: union q1 q2

let rec contains_epsilon (e : regexp) : bool =
  match e with
  | Epsilon -> true
  | Letter _ -> false
  | Union (e1, e2) -> contains_epsilon e1 || contains_epsilon e2
  | Concat (e1, e2) -> contains_epsilon e1 && contains_epsilon e2
  | Star _ -> true

let rec compute_P (e : regexp) : string list =
  match e with
  | Epsilon -> []
  | Letter a -> [a]
  | Union (e1, e2) -> union (compute_P e1) (compute_P e2)
  | Concat (e1, e2) when contains_epsilon e1 ->
    union (compute_P e1) (compute_P e2)
  | Star e1 | Concat (e1, _) -> compute_P e1

let rec compute_D (e : regexp) : string list =
  match e with
  | Epsilon -> []
  | Letter a -> [a]
  | Union (e1, e2) -> union (compute_D e1) (compute_D e2)
  | Concat (e1, e2) when contains_epsilon e2 ->
    union (compute_D e1) (compute_D e2)
  | Star e1 | Concat (_, e1) -> compute_D e1

let rec prod (l1 : string list) (l2 : string list) : string list =
  match l1, l2 with
  | [], _ | _, [] -> []
  | t :: q, l -> union (List.map (fun x -> t ^ x) l) (prod q l)

let rec compute_F (e : regexp) : string list =
  match e with
  | Epsilon | Letter _ -> []
  | Union (e1, e2) -> union (compute_F e1) (compute_F e2)
  | Concat (e1, e2) ->
    let d_e1 = compute_D e1 and p_e2 = compute_P e2 in
    union (union (compute_F e1) (compute_F e2)) (prod d_e1 p_e2)
  | Star e1 ->
    let d_e1 = compute_D e1 and p_e1 = compute_P e1 in
    union (compute_F e1) (prod d_e1 p_e1)

module Tests = struct
  let () =
    let a = Letter "a" and b = Letter "b" in
    let e = Union (Concat (Star a, Star (Concat (a, b))), Concat (a, a)) in
    assert (contains_epsilon e);
    assert (compute_P e = ["a"]);
    assert (compute_D e = ["a"; "b"]);
    assert (compute_F e = ["aa"; "ab"; "ba"]);
    assert (prod ["a"; "c"; "e"] ["b"; "c"] = ["ab"; "ac"; "cb"; "cc"; "eb"; "ec"]);
    assert (not (contains_epsilon (Concat (a, Star b))));
    assert (compute_P (Concat (Star a, b)) = ["a"; "b"]);
    assert (compute_D (Concat (a, Star b)) = ["a"; "b"]);
    assert (compute_F (Star (Union (a, b))) = ["aa"; "ab"; "ba"; "bb"])
end
