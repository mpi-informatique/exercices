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
  ignore e;
  failwith "TODO"

let rec compute_P (e : regexp) : string list =
  match e with
  | Epsilon -> []
  | Letter a -> [a]
  | Union (e1, e2) -> union (compute_P e1) (compute_P e2)
  | Concat (e1, e2) when contains_epsilon e1 ->
    union (compute_P e1) (compute_P e2)
  | Star e1 | Concat (e1, _) -> compute_P e1

let rec compute_D (e : regexp) : string list =
  ignore e;
  failwith "TODO"

let rec prod (l1 : string list) (l2 : string list) : string list =
  ignore (l1, l2);
  failwith "TODO"

let rec compute_F (e : regexp) : string list =
  ignore e;
  failwith "TODO"
