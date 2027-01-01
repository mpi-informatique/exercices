import assert from 'node:assert/strict';
import test from 'node:test';
import { contestLabel, resourceBadgeLabel, resourceBadges } from '../src/lib/labels.ts';
import type { Resource } from '../../shared/src/index.ts';

const base: Resource = {
  id: 'ex', titre: 'Ex', fichier: 'ex.typ', kind: 'exercice', type: 'exercice',
  chapitres: [], competences: [], algorithmes: [], structures: [], langages: [], niveaux: [],
  difficulte: 2, duree: null, concours: null, nombreExercices: 1,
};

test('les oraux omettent l’année et MPI est omise comme filière par défaut', () => {
  assert.equal(contestLabel({ nom: 'CCINP', annee: 2022, filiere: 'MPI', oral: true }), 'CCINP oral');
  assert.equal(contestLabel({ nom: 'ENS', annee: 2017, filiere: 'MP', oral: true }), 'ENS MP oral');
  assert.equal(contestLabel({ nom: 'ENS', annee: 2023, filiere: 'MPI', oral: false }), 'ENS 2023');
  assert.equal(contestLabel({ nom: 'Centrale', annee: 2022, filiere: 'MP', oral: false }), 'Centrale 2022 MP');
  assert.equal(contestLabel({ nom: 'CCINP', annee: 2023 }), 'CCINP 2023');
  assert.equal(contestLabel(null), '');
});

test('un sujet oral TP affiche un badge TP et un badge concours', () => {
  const tpOral: Resource = { ...base, kind: 'document', type: 'tp', concours: { nom: 'CCINP', annee: 2022, filiere: 'MPI', oral: true } };
  assert.deepEqual(resourceBadges(tpOral), [
    { label: 'TP', type: 'tp' },
    { label: 'CCINP oral', type: 'concours' },
  ]);
  assert.equal(resourceBadgeLabel(tpOral), 'TP · CCINP oral');

  const oralTheorique: Resource = { ...base, type: 'concours', concours: { nom: 'CCINP', annee: 2022, filiere: 'MPI', oral: true } };
  assert.deepEqual(resourceBadges(oralTheorique), [{ label: 'CCINP oral', type: 'concours' }]);

  const tpSimple: Resource = { ...base, kind: 'document', type: 'tp', concours: null };
  assert.deepEqual(resourceBadges(tpSimple), [{ label: 'TP', type: 'tp' }]);
});
