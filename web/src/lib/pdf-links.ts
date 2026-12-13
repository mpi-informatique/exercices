export type PdfLink = {
  left: number;
  top: number;
  width: number;
  height: number;
} & (
  | { kind: 'url'; url: string }
  | { kind: 'dest'; page: number; y?: number }
);

export interface LinkDoc {
  numPages: number;
  getDestination(id: string): Promise<unknown[] | null>;
  getPageIndex(ref: unknown): Promise<number>;
}

export interface LinkAnnotation {
  subtype?: string;
  rect?: number[];
  url?: unknown;
  dest?: unknown;
  action?: unknown;
}

export interface LinkViewport {
  convertToViewportPoint(x: number, y: number): number[];
}

async function resolveDest(doc: LinkDoc, raw: unknown): Promise<{ page: number; y?: number } | undefined> {
  const dest = typeof raw === 'string' ? await doc.getDestination(raw).catch(() => null) : raw;
  if (!Array.isArray(dest) || !dest.length) return undefined;
  const [ref, fit, a, b, , d] = dest;
  let idx: number;
  if (typeof ref === 'number') idx = ref;
  else if (ref && typeof ref === 'object') {
    try { idx = await doc.getPageIndex(ref); } catch { return undefined; }
  } else return undefined;
  const page = idx + 1;
  if (!Number.isInteger(page) || page < 1 || page > doc.numPages) return undefined;
  const name = fit && typeof fit === 'object' && 'name' in fit ? (fit as { name?: unknown }).name : undefined;
  const y = name === 'XYZ' ? (typeof b === 'number' ? b : undefined)
    : name === 'FitH' || name === 'FitBH' ? (typeof a === 'number' ? a : undefined)
    : name === 'FitR' ? (typeof d === 'number' ? d : undefined)
    : undefined;
  return { page, y };
}

function resolveAction(action: unknown, page: number, total: number): { page: number } | undefined {
  if (action === 'FirstPage') return { page: 1 };
  if (action === 'LastPage') return { page: total };
  if (action === 'NextPage') return { page: Math.min(total, page + 1) };
  if (action === 'PrevPage') return { page: Math.max(1, page - 1) };
  return undefined;
}

function sameTarget(a: PdfLink, b: PdfLink) {
  return a.kind === 'url' && b.kind === 'url'
    ? a.url === b.url
    : a.kind === 'dest' && b.kind === 'dest' && a.page === b.page && a.y === b.y;
}

function contains(outer: PdfLink, inner: PdfLink, eps = 1) {
  return outer.left <= inner.left + eps
    && outer.top <= inner.top + eps
    && outer.left + outer.width >= inner.left + inner.width - eps
    && outer.top + outer.height >= inner.top + inner.height - eps;
}

// extractPdfLinks convertit les annotations Link d'une page (URL et destinations internes) en zones cliquables dédupliquées.
export async function extractPdfLinks(doc: LinkDoc, page: number, annotations: LinkAnnotation[], viewport: LinkViewport): Promise<PdfLink[]> {
  const raw = await Promise.all(annotations.map(async (annot): Promise<PdfLink | undefined> => {
    if (annot.subtype !== 'Link' || !Array.isArray(annot.rect) || annot.rect.length < 4) return undefined;
    const [x1, y1] = viewport.convertToViewportPoint(annot.rect[0]!, annot.rect[1]!);
    const [x2, y2] = viewport.convertToViewportPoint(annot.rect[2]!, annot.rect[3]!);
    const box = { left: Math.min(x1!, x2!), top: Math.min(y1!, y2!), width: Math.abs(x2! - x1!), height: Math.abs(y2! - y1!) };
    if (typeof annot.url === 'string') return { ...box, kind: 'url', url: annot.url };
    const target = annot.dest != null ? await resolveDest(doc, annot.dest) : resolveAction(annot.action, page, doc.numPages);
    return target ? { ...box, kind: 'dest', ...target } : undefined;
  }));
  const links = raw.filter((link): link is PdfLink => link !== undefined);
  const area = (l: PdfLink) => l.width * l.height;
  return links.filter((link, i) => !links.some((other, j) => {
    if (i === j || !sameTarget(other, link) || !contains(other, link)) return false;
    const da = area(other) - area(link);
    return da > 0 || (da === 0 && j < i);
  }));
}
