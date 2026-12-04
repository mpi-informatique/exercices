#import "/load.typ": exercice, question
#import "/load.typ": sep

#let ex = exercice(
  meta: (
      titre: "Clôture par sur-mot",
      chapitres: ("langages-reguliers", "automates-finis"),
      difficulte: 4,
      niveaux: ("MPI",),
      concours: (nom: "ENS", filiere: "MP", oral: true),
    ),
  corrections: [
      - Question 5 : démonstration du lemme de Higman déplacée avant ses conséquences (anciennement question 8) avec une indication.
      - Questions 9 à 13 : ajoutées au sujet (antichaînes, comparaison avec l'ordre facteur).
    ],
)[
  On fixe un alphabet fini non vide $Sigma$.
  Étant donnés deux mots $w,w' in Sigma^*$, on dit que $w'$ est un *sur-mot* de $w$, noté $w ≼ w'$, s'il existe une fonction strictement croissante $phi$ de ${1,dots,abs(w)}$ dans ${1,dots,abs(w')}$ telle que $w_i=w'_(phi(i))$ pour tout $1<=i<=abs(w)$.
  Étant donné un langage $L$, on note $overline(L)$ le langage des sur-mots de mots de $L$ :
  $ overline(L)={w' in Sigma^* | exists w in L, w ≼ w'}. $

  #question[
          On pose $L_0=cal(L)(a b^* a)$ et $L_1=cal(L)((a b)^*)$, sur un alphabet contenant $a$ et $b$.
          Donner une expression régulière pour $overline(L_0)$ et $overline(L_1)$.
        ][
          $overline(L_0)$ est le langage des mots contenant au moins deux $a$, soit $Sigma^* a Sigma^* a Sigma^*$.
          En effet, tout sur-mot d'un mot de $L_0$ contient deux $a$ et, réciproquement, un mot contenant deux $a$ est un sur-mot de $a a in L_0$.
          On a $overline(L_1)=Sigma^*$ puisque $epsilon in L_1$.
        ]

  #question[
          Montrer que, pour tout langage $L$, on a $overline(overline(L))=overline(L)$.
        ][
          La relation $≼$ est réflexive et transitive : pour la transitivité, on compose les fonctions strictement croissantes témoignant de $w ≼ w'$ et $w' ≼ w''$.
          Leur composition témoigne de $w ≼ w''$.

          Par réflexivité, $overline(L) subset.eq overline(overline(L))$.
          Réciproquement, si $u'' in overline(overline(L))$, il existe $u' in overline(L)$ tel que $u' ≼ u''$, puis $u in L$ tel que $u ≼ u'$.
          Par transitivité, $u ≼ u''$, donc $u'' in overline(L)$.
        ]

  #question[
          Existe-t-il des langages $L'$ pour lesquels il n'existe aucun langage $L$ tel que $overline(L)=L'$ ?
        ][
          Oui : tout langage fini non vide convient.
          Si $L$ est non vide et $m in L$, alors $m Sigma^* subset.eq overline(L)$, donc $overline(L)$ est infini puisque l'alphabet est non vide.
          Si $L=emptyset$, sa clôture est vide.

          On peut aussi prendre $L'=L_0$ : si $overline(L)=L_0$, l'idempotence donnerait $L_0=overline(L_0)$, ce qui est faux d'après la question 1.
        ]

  #question[
          Montrer que, pour tout langage régulier $L$, le langage $overline(L)$ est régulier.
        ][
          Soit $A$ un automate fini non déterministe reconnaissant $L$.
          On construit $A'$ en ajoutant, à chaque état, une boucle pour chaque lettre de $Sigma$.
          Les états initiaux et finaux restent inchangés.

          Si $u$ est accepté par $A$ et $u ≼ u'$, un chemin acceptant pour $u'$ suit les transitions de $A$ aux positions correspondant aux lettres de $u$, et les boucles ajoutées aux autres positions.
          Réciproquement, d'un chemin acceptant dans $A'$, on retire les passages par les boucles ajoutées : les transitions restantes forment un chemin acceptant dans $A$, portant un sous-mot du mot initial.
          Ainsi $cal(L)(A')=overline(L)$.

          Une autre preuve procède par induction structurelle avec les identités
          $
            overline(emptyset)=emptyset, #sep overline({epsilon})=Sigma^*,
            #sep overline({a})=Sigma^* a Sigma^*,
          $
          $
            overline(L_1 L_2)=overline(L_1) overline(L_2), #sep
            overline(L_1 union L_2)=overline(L_1) union overline(L_2),
          $
          $ overline(L^*)=Sigma^*. $
          La dernière identité vient de $epsilon in L^*$ ; en revanche, $overline(L^*)=overline(L)^*$ est faux en général (prendre $Sigma={a,b}$ et $L={a}$).
        ]

  #question[
          Montrer que, pour toute suite $(w_n)_(n in NN)$ de mots de $Sigma^*$, il existe $i<j$ tels que $w_i ≼ w_j$.

          _Indication._ Raisonner par l'absurde en appelant *mauvaise* une suite ne vérifiant pas cette propriété. Construire une mauvaise suite terme à terme en choisissant successivement chaque $w_n$ de taille minimale parmi les mots pouvant prolonger $(w_0, dots, w_(n-1))$ en une mauvaise suite, puis extraire une sous-suite de mots commençant par une même lettre $a in Sigma$ pour contredire la minimalité en retirant cette lettre.
        ][
          C'est le lemme de Higman pour un alphabet fini.
          Appelons *mauvaise* une suite $(w_n)$ pour laquelle il n'existe aucun $i<j$ tel que $w_i ≼ w_j$.
          Supposons qu'une telle suite existe.

          Construisons une mauvaise suite minimale : $w_0$ est de taille minimale parmi les mots pouvant commencer une mauvaise suite ; une fois $w_0,dots,w_(n-1)$ fixés, on choisit $w_n$ de taille minimale parmi les mots permettant de prolonger ce préfixe en une mauvaise suite.
          La suite obtenue est mauvaise, car chaque préfixe possède un prolongement mauvais.

          Aucun $w_n$ n'est vide, puisque $epsilon$ est sous-mot de tout mot suivant.
          Comme $Sigma$ est fini, une lettre $a$ commence une infinité de mots de la suite.
          Écrivons $w_(i_j)=a v_j$, où $i_0<i_1<dots$ sont les indices correspondants.
          Considérons la nouvelle suite
          $ w_0,dots,w_(i_0-1),v_0,v_1,v_2,dots. $
          Elle est encore mauvaise :
          - deux mots du préfixe ne sont pas comparables dans cet ordre, par hypothèse ;
          - si $w_r ≼ v_j$ avec $r<i_0$, alors $w_r ≼ w_(i_j)$, contradiction ;
          - si $v_j ≼ v_k$ avec $j<k$, alors $a v_j ≼ a v_k$, donc $w_(i_j) ≼ w_(i_k)$, contradiction.

          Cette suite coïncide avec la suite minimale jusqu'à l'indice $i_0-1$, puis contient $v_0$, plus court d'une lettre que $w_(i_0)$.
          Elle contredit le choix minimal de $w_(i_0)$.
          Il n'existe donc pas de mauvaise suite.
        ]

  #question[
          En déduire que, pour tout langage $L$, non nécessairement régulier, il existe un langage fini $F subset.eq L$ tel que $overline(F)=overline(L)$.
        ][
          Si $L=emptyset$, prendre $F=emptyset$.
          Sinon, on énumère les mots de $L$ dans une suite infinie $(w_n)$, éventuellement avec des répétitions.
          Une position $i$ est dite *innovante* s'il n'existe aucun $j<i$ avec $w_j ≼ w_i$.
          On prend $F={w_i | i " est innovante"}$.

          Il n'y a qu'un nombre fini de positions innovantes : sinon, la sous-suite des mots situés à ces positions contredirait la question 5.
          Ainsi $F$ est fini, et $F subset.eq L$ donne $overline(F) subset.eq overline(L)$.

          Par récurrence sur $i$, on montre que $w_i in overline(F)$.
          Si $i$ est innovante, $w_i in F$.
          Sinon, il existe $j<i$ tel que $w_j ≼ w_i$ ; l'hypothèse de récurrence et la transitivité donnent encore $w_i in overline(F)$.
          Ainsi $L subset.eq overline(F)$ et, par monotonie et par la question 2, $overline(L) subset.eq overline(overline(F))=overline(F)$.
        ]

  #question[
          Un langage $L$ est *clos par sur-mots* si, pour tout $u in L$ et tout $v in Sigma^*$ tel que $u ≼ v$, on a $v in L$.
          Déduire de la question précédente que tout langage clos par sur-mots est régulier.
        ][
          Par définition, $L=overline(L)$.
          La question 6 fournit un langage fini $F subset.eq L$ tel que $overline(F)=overline(L)=L$.
          Le langage $F$ est régulier car fini ; sa clôture est régulière par la question 4.
        ]

  #question[
          On admet que les langages réguliers sont stables par complémentaire.
          Un langage $L$ est *clos par sous-mots* si, pour tout $u in L$ et tout $v in Sigma^*$ tel que $v ≼ u$, on a $v in L$.
          Montrer que tout langage clos par sous-mots est régulier.
        ][
          Son complémentaire $L'=Sigma^* without L$ est clos par sur-mots.
          En effet, si $u in L'$ et $u ≼ v$, on ne peut avoir $v in L$, car la clôture par sous-mots donnerait $u in L$, contradiction.
          Par la question 7, $L'$ est régulier.
          Son complémentaire $L$ est donc régulier.
        ]

  Une *antichaîne* est un ensemble $A subset.eq Sigma^*$ de mots deux à deux incomparables : si $u, v in A$ et $u ≼ v$, alors $u = v$.
  Elle est *maximale* si, pour tout $w in Sigma^* without A$, l'ensemble $A union {w}$ n'est pas une antichaîne.
  On note $underline(L)$ le langage des sous-mots de mots de $L$ :
  $ underline(L) = {w in Sigma^* | exists u in L, w ≼ u}. $

  #question[
          Montrer que toute antichaîne est finie.
          Montrer que, pour tout $n in NN$, $Sigma^n$ est une antichaîne maximale.
        ][
          Supposons qu'une antichaîne $A$ soit infinie et choisissons une suite $(w_n)$ d'éléments de $A$ deux à deux distincts.
          Le lemme de Higman fournit $i<j$ tels que $w_i ≼ w_j$, donc $w_i = w_j$ puisque $A$ est une antichaîne : contradiction.

          Si $u ≼ v$ avec $abs(u) = abs(v) = n$, la seule fonction strictement croissante de ${1, dots, n}$ dans lui-même est l'identité, donc $u = v$.
          Ainsi $Sigma^n$ est une antichaîne.
          Soit $w in.not Sigma^n$.
          Si $abs(w) > n$, le préfixe de taille $n$ de $w$ appartient à $Sigma^n$ et est un sous-mot de $w$.
          Si $abs(w) < n$, on fixe une lettre $a in Sigma$ : $w$ est un sous-mot de $w a^(n - abs(w)) in Sigma^n$.
          Dans les deux cas, $w$ est comparable à un mot de $Sigma^n$ distinct de $w$, donc $Sigma^n union {w}$ n'est pas une antichaîne.
        ]

  #question[
          Soit $A$ une antichaîne.
          Montrer que $A$ est maximale si et seulement si $Sigma^* = overline(A) union underline(A)$.
          En déduire que, si $A$ est maximale, $Sigma^* without overline(A)$ est fini.
        ][
          Pour $w in.not A$, l'ensemble $A union {w}$ est une antichaîne si et seulement si $w$ n'est comparable à aucun mot de $A$, c'est-à-dire si $w in.not overline(A) union underline(A)$.
          Ainsi $A$ est maximale si et seulement si $Sigma^* without A subset.eq overline(A) union underline(A)$.
          Comme $A subset.eq overline(A)$ par réflexivité, cela équivaut à $Sigma^* = overline(A) union underline(A)$.

          Si $A$ est maximale, on obtient $Sigma^* without overline(A) subset.eq underline(A)$.
          Or $A$ est finie par la question précédente et un mot de taille $n$ possède au plus $2^n$ sous-mots.
          Donc $underline(A)$ est fini, de cardinal au plus $sum_(u in A) 2^abs(u)$, et $Sigma^* without overline(A)$ aussi.
        ]

  #question[
          On suppose dans cette question que $Sigma = {a, b}$.
          Une antichaîne $A$ telle que $Sigma^* without overline(A)$ est fini est-elle nécessairement maximale ?
        ][
          Non : prenons $A = {a a, b a, b b}$, qui est une antichaîne d'après la question 9.

          Soit $w = w_1 dots w_n in.not overline(A)$ avec $n >= 2$.
          Pour tous $i<j$, le sous-mot $w_i w_j$ de $w$ n'appartient pas à $A$, donc vaut $a b$.
          Toute lettre de $w$ sauf la dernière vaut donc $a$, et toute lettre sauf la première vaut $b$.
          Si $n >= 3$, la lettre $w_2$ vaudrait à la fois $a$ et $b$, donc $n = 2$ et $w = a b$.
          Ainsi $Sigma^* without overline(A) = {epsilon, a, b, a b}$ est fini.

          Pourtant, $A union {a b} = Sigma^2$ est une antichaîne, donc $A$ n'est pas maximale.
        ]

  Pour $u, v in Sigma^*$, on note $u ⊑ v$ lorsque $u$ est un facteur de $v$, c'est-à-dire lorsque $v = x u y$ avec $x, y in Sigma^*$.
  Pour un langage $S$, l'analogue de $overline(S)$ pour cet ordre est $Sigma^* S Sigma^*$, l'ensemble des mots qui possèdent un facteur dans $S$.
  On suppose que $Sigma$ contient deux lettres distinctes $a$ et $b$.

  #question[
          Montrer que le résultat de la question 5 devient faux lorsqu'on remplace $≼$ par $⊑$.
          Donner un langage $S$ tel que $Sigma^* S Sigma^* != Sigma^* F Sigma^*$ pour tout langage fini $F$.
        ][
          Si $a b^m a ⊑ a b^n a$, le facteur $a b^m a$ contient deux $a$.
          Comme $a b^n a$ n'en contient que deux, ce facteur commence à la première lettre et finit à la dernière, donc $m = n$.
          La suite $(a b^n a)_(n in NN)$ ne possède donc aucun couple $i<j$ tel que $a b^i a ⊑ a b^j a$.
          Autrement dit, $S = {a b^n a | n in NN}$ est une antichaîne infinie pour $⊑$.

          Ce langage $S$ convient pour la seconde partie.
          Supposons que $Sigma^* S Sigma^* = Sigma^* F Sigma^*$ avec $F$ fini, et choisissons $N$ strictement supérieur à la taille de chaque mot de $F$.
          Le mot $a b^N a$ appartient à $Sigma^* S Sigma^*$, donc possède un facteur $f in F$.
          Comme $f in Sigma^* S Sigma^*$, il possède lui-même un facteur $a b^m a$.
          Alors $a b^m a ⊑ f ⊑ a b^N a$, donc $m = N$ d'après ce qui précède et $abs(f) >= N + 2$, ce qui contredit le choix de $N$.

          Contrairement à la question 6, on ne peut donc pas remplacer $S$ par une partie finie.
          Dans l'exercice « Ensembles inévitables de mots », une telle extraction n'est possible que parce que l'ensemble des mots évitant $S$ est supposé fini.
        ]

  #question[
          Un langage $L$ est *clos par sur-facteurs* si $x u y in L$ pour tout $u in L$ et tous $x, y in Sigma^*$.
          Un tel langage est-il nécessairement régulier ?
        ][
          Non. Posons $S = {a b^(n^2) a | n in NN}$ et $L = Sigma^* S Sigma^*$, qui est clos par sur-facteurs.
          Pour $k in NN$, le mot $a b^k a$ appartient à $L$ si et seulement s'il possède un facteur $a b^(n^2) a$.
          D'après la question précédente, ce facteur est alors le mot tout entier, donc
          $ L ∩ cal(L)(a b^* a) = {a b^(n^2) a | n in NN}. $

          Supposons $L$ régulier.
          Cette intersection est alors régulière et le lemme de l'étoile lui fournit un entier $p >= 1$.
          Le mot $w = a b^(p^2) a$ se décompose en $w = x y z$ avec $abs(x y) <= p$, $abs(y) >= 1$ et $x y^k z$ dans l'intersection pour tout $k in NN$.
          Si $y$ contient la première lettre $a$, le mot $x z$ ne contient qu'un $a$ : contradiction.
          Sinon, $y = b^t$ avec $1 <= t <= p - 1$ et $x z = a b^(p^2 - t) a$.
          Or $(p-1)^2 = p^2 - 2p + 1 < p^2 - t < p^2$, donc $p^2 - t$ n'est pas un carré : contradiction.

          _Autre preuve._
          Pour $P subset.eq NN$, le langage $L_P = Sigma^* {a b^n a | n in P} Sigma^*$ est clos par sur-facteurs et vérifie $L_P ∩ cal(L)(a b^* a) = {a b^n a | n in P}$ par le même argument.
          L'application $P |-> L_P$ est donc injective.
          Comme l'ensemble des parties de $NN$ n'est pas dénombrable, alors que les expressions régulières le sont, l'un des $L_P$ n'est pas régulier.

          La question 7 n'a donc pas d'analogue pour les facteurs.
        ]
]
