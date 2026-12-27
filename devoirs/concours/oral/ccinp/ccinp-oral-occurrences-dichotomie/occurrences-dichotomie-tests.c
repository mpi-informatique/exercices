#include <assert.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static int _tp_tab[17] = {0, 1, 1, 2, 2, 2, 4, 4, 5, 6, 6, 6, 8, 8, 8, 8, 9};
static int _tp_occ[10] = {1, 2, 3, 0, 2, 1, 3, 0, 4, 1};
static int _tp_fst[10] = {0, 1, 3, -1, 6, 8, 9, -1, 12, 16};

static void _tp_test_nb_occurrences(void) {
  assert(nb_occurrences(0, _tp_tab, 0) == 0);
  assert(nb_occurrences(1, _tp_tab, 0) == 1);
  assert(nb_occurrences(1, _tp_tab, 1) == 0);
  assert(nb_occurrences(2, _tp_tab, 0) == 1);
  for (int i = 0; i < 10; i++) {
    assert(nb_occurrences(17, _tp_tab, i) == _tp_occ[i]);
  }
  assert(nb_occurrences(17, _tp_tab, -1) == 0);
  assert(nb_occurrences(17, _tp_tab, 10) == 0);

  int non_trie[5] = {3, 1, 3, 2, 3};
  assert(nb_occurrences(5, non_trie, 3) == 3);
  assert(nb_occurrences(5, non_trie, 4) == 0);
}

static void _tp_test_une_occurrence(void) {
  assert(une_occurrence(0, _tp_tab, 0) == -1);
  assert(une_occurrence(1, _tp_tab, 0) == 0);
  assert(une_occurrence(1, _tp_tab, 1) == -1);
  assert(une_occurrence(2, _tp_tab, 0) == 0);
  for (int i = 0; i < 10; i++) {
    int k = une_occurrence(17, _tp_tab, i);
    if (_tp_occ[i] > 0) {
      assert(0 <= k && k < 17 && _tp_tab[k] == i);
    } else {
      assert(k == -1);
    }
  }
  assert(une_occurrence(17, _tp_tab, -1) == -1);
  assert(une_occurrence(17, _tp_tab, 10) == -1);
}

static void _tp_test_premiere_occurrence(void) {
  assert(premiere_occurrence(0, _tp_tab, 0) == -1);
  assert(premiere_occurrence(1, _tp_tab, 0) == 0);
  assert(premiere_occurrence(1, _tp_tab, 1) == -1);
  assert(premiere_occurrence(2, _tp_tab, 0) == 0);
  for (int i = 0; i < 10; i++) {
    assert(premiere_occurrence(17, _tp_tab, i) == _tp_fst[i]);
  }
  assert(premiere_occurrence(17, _tp_tab, -1) == -1);
  assert(premiere_occurrence(17, _tp_tab, 10) == -1);

  int egaux[5] = {7, 7, 7, 7, 7};
  assert(premiere_occurrence(5, egaux, 7) == 0);
}

static void _tp_test_nombre_occurrences(void) {
  assert(nombre_occurrences(0, _tp_tab, 0) == 0);
  assert(nombre_occurrences(1, _tp_tab, 0) == 1);
  assert(nombre_occurrences(1, _tp_tab, 1) == 0);
  assert(nombre_occurrences(2, _tp_tab, 0) == 1);
  for (int i = 0; i < 10; i++) {
    assert(nombre_occurrences(17, _tp_tab, i) == _tp_occ[i]);
  }
  assert(nombre_occurrences(17, _tp_tab, -1) == 0);
  assert(nombre_occurrences(17, _tp_tab, 10) == 0);

  int egaux[5] = {7, 7, 7, 7, 7};
  assert(nombre_occurrences(5, egaux, 7) == 5);
  assert(nombre_occurrences(5, egaux, 6) == 0);
}

int main(int argc, char **argv) {
  const char *noms[] = {
    "nb_occurrences",
    "une_occurrence",
    "premiere_occurrence",
    "nombre_occurrences",
  };
  void (*fns[])(void) = {
    _tp_test_nb_occurrences,
    _tp_test_une_occurrence,
    _tp_test_premiere_occurrence,
    _tp_test_nombre_occurrences,
  };
  int nb = (int)(sizeof(noms) / sizeof(noms[0]));
  if (argc == 2 && strcmp(argv[1], "--list") == 0) {
    for (int i = 0; i < nb; i++) printf("%s\n", noms[i]);
    return 0;
  }
  int debut = argc == 2 ? atoi(argv[1]) : 0;
  int fin = argc == 2 ? debut + 1 : nb;
  if (debut < 0 || fin > nb) return 2;
  for (int i = debut; i < fin; i++) {
    fns[i]();
    printf("[TEST] PASS %s\n", noms[i]);
  }
  return 0;
}
