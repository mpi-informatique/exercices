let echec f = (* vérifie qu'un appel lève une exception *)
  try ignore (f ()); false
  with _ -> true

(* Question 2 : dictionnaire persistant *)

type ('a, 'b) dict = Todo (* à remplacer par un ABR *)

let creer_dictionnaire () : ('a, 'b) dict =
  failwith "TODO: creer_dictionnaire"

let rec trouver (k : 'a) (d : ('a, 'b) dict) : 'b option =
  failwith "TODO: trouver"

let rec inserer (k : 'a) (v : 'b) (d : ('a, 'b) dict) : ('a, 'b) dict =
  failwith "TODO: inserer"

let test_dict () =
  let d = inserer "b" 2 (inserer "a" 1 (creer_dictionnaire ())) in
  assert (trouver "a" (creer_dictionnaire ()) = None);
  assert (trouver "a" d = Some 1);
  assert (trouver "b" d = Some 2);
  assert (trouver "a" (inserer "a" 10 d) = Some 10);
  assert (trouver "a" d = Some 1)

(* Inférence avec annotation des paramètres *)

type typ1 =
  | Int
  | Arrow of typ1 * typ1 (* t1 -> t2 *)
  | Product of typ1 * typ1 (* t1 * t2 *)

type expression1 =
  | Var of string
  | Const of int
  | Op of string (* (int * int) -> int *)
  | Fun of string * typ1 * expression1 (* fun (x : t) -> e *)
  | App of expression1 * expression1 (* e1 e2 *)
  | Couple of expression1 * expression1 (* e1, e2 *)
  (* Let (x, e1, e2) représente let x = e1 in e2 *)
  | Let of string * expression1 * expression1

(* Question 5 *)

let rec print_typ1 (t : typ1) : unit =
  failwith "TODO: print_typ1"

let rec print_expression1 (e : expression1) : unit =
  failwith "TODO: print_expression1"

let test_print1 () =
  let e = Let ("f", Fun ("x", Int, App (Op "+", Couple (Var "x", Const 1))), App (Var "f", Const 2)) in
  print_expression1 e; print_newline (); 
  print_typ1 (Arrow (Product (Int, Int), Int)); print_newline ()

(* Question 6 *)

let typ_expr (e : expression1) : typ1 =
  let rec aux (env : (string, typ1) dict) (e : expression1) : typ1 = (* aux env e renvoie le type de e dans env *)
    match e with
    | Var x -> failwith "TODO"
    | Const _ -> failwith "TODO"
    | Op _ -> failwith "TODO"
    | Fun (x, t, e) -> failwith "TODO"
    | App (e1, e2) -> failwith "TODO"
    | Couple (e1, e2) -> failwith "TODO"
    | Let (x, e1, e2) -> failwith "TODO"
  in
  aux (creer_dictionnaire ()) e

let test_typ_expr () =
  let e1 = Let ("f", Fun ("x", Int, App (Op "+", Couple (Var "x", Const 1))), App (Var "f", Const 2)) in
  assert (typ_expr e1 = Int);
  let e2 =
    Fun ("f", Arrow (Int, Int), Fun ("g", Arrow (Int, Int), Fun ("x", Int, App (Var "f", App (Var "g", Var "x")))))
  in
  assert (typ_expr e2 = Arrow (Arrow (Int, Int), Arrow (Arrow (Int, Int), Arrow (Int, Int))));
  assert (echec (fun () -> typ_expr (Fun ("x", Int, App (Var "x", Var "x")))))

(* Inférence sans annotation *)

type typ2 =
  | Int
  | Arrow of typ2 * typ2
  | Product of typ2 * typ2
  | Tvar of int (* variable de type *)

type expression2 =
  | Var of string
  | Const of int
  | Op of string
  | Fun of string * expression2 (* sans annotation de type *)
  | App of expression2 * expression2
  | Couple of expression2 * expression2
  | Let of string * expression2 * expression2

(* Question 8 *)

let rec appliquer (s : (int, typ2) dict) (t : typ2) : typ2 =
  failwith "TODO: appliquer"

let test_appliquer () =
  (* s = {0 -> 1, 1 -> int} : appliquer s (0 -> 2) = int -> 2 *)
  let s = inserer 1 Int (inserer 0 (Tvar 1) (creer_dictionnaire ())) in
  assert (appliquer s (Arrow (Tvar 0, Tvar 2)) = Arrow (Int, Tvar 2))

(* Question 9 *)

let rec unification (s : (int, typ2) dict) (t1 : typ2) (t2 : typ2) : (int, typ2) dict =
  failwith "TODO: unification"

let test_unification () =
  let s0 = creer_dictionnaire () in
  (* ('a -> int) = ('b -> 'c) : unifiable en 'b -> int *)
  let s1 = unification s0 (Arrow (Tvar 0, Int)) (Arrow (Tvar 1, Tvar 2)) in
  assert (match appliquer s1 (Arrow (Tvar 0, Int)) with Arrow (Tvar _, Int) -> true | _ -> false);
  (* ('a -> 'a) = (int -> 'b) : unifiable en int -> int *)
  let s2 = unification s0 (Arrow (Tvar 0, Tvar 0)) (Arrow (Int, Tvar 1)) in
  assert (appliquer s2 (Arrow (Tvar 0, Tvar 0)) = Arrow (Int, Int));
  (* ('a -> int) = ('b * 'c) : échec *)
  assert (echec (fun () -> unification s0 (Arrow (Tvar 0, Int)) (Product (Tvar 1, Tvar 2))));
  (* 'a = ('a -> int) : échec (type infini) *)
  assert (echec (fun () -> unification s0 (Tvar 0) (Arrow (Tvar 0, Int))))

(* Questions 10 et 12 *)

let w (e : expression2) : typ2 =
  failwith "TODO: w"

let test_w () =
  (* fun x -> x + x : int -> int *)
  assert (w (Fun ("x", App (Op "+", Couple (Var "x", Var "x")))) = Arrow (Int, Int));
  (* fun x -> x 2 : (int -> 'a) -> 'a *)
  assert (match w (Fun ("x", App (Var "x", Const 2))) with Arrow (Arrow (Int, Tvar a), Tvar b) -> a = b | _ -> false);
  (* (fun f -> (+) (f 1)) (fun x -> x) : échec *)
  assert (echec (fun () -> w (App (Fun ("f", App (Op "+", App (Var "f", Const 1))), Fun ("x", Var "x")))));
  (* fun x -> (x 1, x (1, 2)) : échec *)
  assert (echec (fun () -> w (Fun ("x", Couple (App (Var "x", Const 1), App (Var "x", Couple (Const 1, Const 2)))))))

let test_w_poly () =
  let id = Fun ("x", Var "x") in
  (* let f = fun x -> x + 1 in f 2 : int *)
  assert (w (Let ("f", Fun ("x", App (Op "+", Couple (Var "x", Const 1))), App (Var "f", Const 2))) = Int);
  (* let f = id in f f : 'a -> 'a *)
  assert (match w (Let ("f", id, App (Var "f", Var "f"))) with Arrow (Tvar a, Tvar b) -> a = b | _ -> false);
  (* let id = id in (id 1, id (1, 2)) : int * (int * int) *)
  assert (w (Let ("id", id, Couple (App (Var "id", Const 1), App (Var "id", Couple (Const 1, Const 2))))) = Product (Int, Product (Int, Int)));
  (* fun x -> let z = x in (z 1, z (1, 2)) : échec (x n'est pas polymorphe) *)
  assert (echec (fun () -> w (Fun ("x", Let ("z", Var "x", Couple (App (Var "z", Const 1), App (Var "z", Couple (Const 1, Const 2))))))))
