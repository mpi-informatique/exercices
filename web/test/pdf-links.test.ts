import assert from 'node:assert/strict';
import test from 'node:test';
import { extractPdfLinks, type LinkDoc, type LinkViewport } from '../src/lib/pdf-links.ts';

const vp: LinkViewport = {
  convertToViewportPoint: (x, y) => [x, 800 - y],
};

function makeDoc(refs: Map<object, number>, named: Record<string, unknown[]> = {}, numPages = 4): LinkDoc {
  return {
    numPages,
    getDestination: async id => named[id] ?? null,
    getPageIndex: async ref => {
      const idx = refs.get(ref as object);
      if (idx === undefined) throw new Error('unknown ref');
      return idx;
    },
  };
}

test('extractPdfLinks gère les liens URL, les destinations explicites, nommées et les actions', async () => {
  const ref2 = { num: 20, gen: 0 };
  const ref4 = { num: 40, gen: 0 };
  const doc = makeDoc(new Map([[ref2, 1], [ref4, 3]]), {
    'pb-arret': [ref2, { name: 'FitH' }, 606.25],
  });

  const links = await extractPdfLinks(doc, 1, [
    { subtype: 'Link', url: 'https://example.org', rect: [10, 700, 110, 720] },
    { subtype: 'Link', dest: [ref4, { name: 'XYZ' }, 41, 209.5, 0], rect: [20, 600, 80, 615] },
    { subtype: 'Link', dest: 'pb-arret', rect: [30, 500, 90, 515] },
    { subtype: 'Link', action: 'NextPage', rect: [40, 400, 60, 420] },
    { subtype: 'Link', dest: 'inconnue', rect: [50, 300, 70, 320] },
    { subtype: 'Text', rect: [0, 0, 10, 10] },
  ], vp);

  assert.deepEqual(links, [
    { kind: 'url', url: 'https://example.org', left: 10, top: 80, width: 100, height: 20 },
    { kind: 'dest', page: 4, y: 209.5, left: 20, top: 185, width: 60, height: 15 },
    { kind: 'dest', page: 2, y: 606.25, left: 30, top: 285, width: 60, height: 15 },
    { kind: 'dest', page: 2, left: 40, top: 380, width: 20, height: 20 },
  ]);
});

test('extractPdfLinks déduplique les boîtes imbriquées vers une même cible', async () => {
  const ref1 = { num: 10, gen: 0 };
  const doc = makeDoc(new Map([[ref1, 0]]));

  const links = await extractPdfLinks(doc, 1, [
    { subtype: 'Link', dest: [ref1, { name: 'XYZ' }, 41, 606, 0], rect: [168, 605, 200, 618] },
    { subtype: 'Link', dest: [ref1, { name: 'XYZ' }, 41, 606, 0], rect: [168, 608, 200, 615] },
    { subtype: 'Link', dest: [ref1, { name: 'XYZ' }, 41, 606, 0], rect: [168, 608, 200, 615] },
  ], vp);

  assert.equal(links.length, 1);
  assert.deepEqual(links[0], { kind: 'dest', page: 1, y: 606, left: 168, top: 182, width: 32, height: 13 });
});
