#include <assert.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>

int nb_occurrences(int n, int* tab, int x) {
  int c = 0;
  for (int i = 0; i < n; i++)
    if (tab[i] == x) c++;
  return c;
}

int une_occurrence(int n, int* tab, int x) {
  int d = 0;
  int f = n - 1;
  int res = -1;
  while (d <= f) {
    int m = d + (f - d) / 2;
    if (tab[m] == x) {
      res = m;
      break;
    } else if (tab[m] < x) {
      d = m + 1;
    } else {
      f = m - 1;
    }
  }
  return res;
}

int premiere_occurrence(int n, int* tab, int x) {
  int d = 0;
  int f = n - 1;
  int res = -1;
  while (d <= f) {
    int m = d + (f - d) / 2;
    if (tab[m] == x) {
      res = m;
      f = m - 1; // continuer à gauche pour trouver un éventuel indice plus petit
    } else if (tab[m] < x) {
      d = m + 1;
    } else {
      f = m - 1;
    }
  }
  return res;
}

int derniere_occurrence(int n, int* tab, int x) {
  int d = 0;
  int f = n - 1;
  int res = -1;
  while (d <= f) {
    int m = d + (f - d) / 2;
    if (tab[m] == x) {
      res = m;
      d = m + 1; // continuer à droite pour trouver un éventuel indice plus grand
    } else if (tab[m] < x) {
      d = m + 1;
    } else {
      f = m - 1;
    }
  }
  return res;
}

int nombre_occurrences(int n, int* tab, int x) {
  int p = premiere_occurrence(n, tab, x);
  if (p == -1) return 0;
  return derniere_occurrence(n, tab, x) - p + 1;
}

int main(void) {
  int tab[17] = {0, 1, 1, 2, 2, 2, 4, 4, 5, 6, 6, 6, 8, 8, 8, 8, 9};
  int occ[10] = {1, 2, 3, 0, 2, 1, 3, 0, 4, 1};
  int fst[10] = {0, 1, 3, -1, 6, 8, 9, -1, 12, 16};

  assert(nb_occurrences(0, tab, 0) == 0);
  assert(nb_occurrences(1, tab, 0) == 1);
  assert(nb_occurrences(1, tab, 1) == 0);
  assert(nb_occurrences(2, tab, 0) == 1);
  for (int i = 0; i < 10; i++) assert(nb_occurrences(17, tab, i) == occ[i]);

  assert(une_occurrence(0, tab, 0) == -1);
  assert(une_occurrence(1, tab, 0) == 0);
  assert(une_occurrence(1, tab, 1) == -1);
  assert(une_occurrence(2, tab, 0) == 0);
  for (int i = 0; i < 10; i++) {
    int k = une_occurrence(17, tab, i);
    if (occ[i] > 0) assert(0 <= k && k < 17 && tab[k] == i);
    else assert(k == -1);
  }

  assert(premiere_occurrence(0, tab, 0) == -1);
  assert(premiere_occurrence(1, tab, 0) == 0);
  assert(premiere_occurrence(1, tab, 1) == -1);
  assert(premiere_occurrence(2, tab, 0) == 0);
  for (int i = 0; i < 10; i++) assert(premiere_occurrence(17, tab, i) == fst[i]);

  assert(nombre_occurrences(0, tab, 0) == 0);
  assert(nombre_occurrences(1, tab, 0) == 1);
  assert(nombre_occurrences(1, tab, 1) == 0);
  assert(nombre_occurrences(2, tab, 0) == 1);
  for (int i = 0; i < 10; i++) assert(nombre_occurrences(17, tab, i) == occ[i]);

  return 0;
}
