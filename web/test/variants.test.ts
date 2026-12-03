import assert from 'node:assert/strict';
import test from 'node:test';
import { availableVariants, compilationInputs, pdfFilename } from '../../shared/src/index.ts';

test('les cours, corrigés, présentations et compétences ont des paramètres et noms distincts', () => {
  assert.deepEqual(availableVariants('cours-presentation'), ['enonce', 'corrige', 'presentation']);
  assert.deepEqual(availableVariants('cours-presentation', true), ['enonce', 'corrige', 'presentation', 'competences']);
  for (const [variant, format, name] of [
    ['enonce', 'cours', 'cours-kleene.pdf'],
    ['corrige', 'cours', 'cours-kleene-cor.pdf'],
    ['presentation', 'presentation', 'presentation-kleene.pdf'],
    ['competences', 'competences', 'competences-kleene.pdf'],
  ] as const) {
    assert.deepEqual(compilationInputs(variant, 'cours-presentation'), { format, corrige: String(variant === 'corrige') });
    assert.equal(pdfFilename('chapitres/langages/cours/cours-kleene.typ', variant, 'cours-presentation'), name);
  }
  assert.deepEqual(availableVariants('cours'), ['enonce', 'corrige']);
  assert.deepEqual(availableVariants('cours', true), ['enonce', 'corrige', 'competences']);
  assert.equal(pdfFilename('chapitres/support.typ', 'corrige', 'cours'), 'support-cor.pdf');
  assert.equal(pdfFilename('chapitres/support.typ', 'competences', 'cours'), 'competences-support.pdf');
  assert.deepEqual(compilationInputs('corrige', 'cours'), { corrige: 'true' });
  assert.deepEqual(compilationInputs('competences', 'cours'), { format: 'competences', corrige: 'false' });
  assert.deepEqual(availableVariants('presentation'), ['enonce']);
  assert.deepEqual(availableVariants('competences'), ['enonce']);
  assert.equal(pdfFilename('chapitres/support.typ', 'enonce', 'presentation'), 'support.pdf');
  assert.deepEqual(availableVariants('td'), ['enonce', 'corrige']);
  assert.equal(pdfFilename('chapitres/exercice.typ', 'corrige', 'exercice'), 'exercice-cor.pdf');
});
