// Le lecteur choisit son interface et sa couche d'annotations. Les deux sites
// utilisent les mêmes ressources, le même viewport et le même rendu HiDPI.
export function pdfSource(data: Uint8Array<ArrayBuffer> | ArrayBuffer, assets: string) {
  return { data: data.slice(0), cMapUrl: assets + 'cmaps/', cMapPacked: true, standardFontDataUrl: assets + 'standard_fonts/', wasmUrl: assets + 'wasm/' };
}

type Viewport = { width: number; height: number };
type Page<V extends Viewport, Task> = {
  getViewport(options: { scale: number }): V;
  render(options: { canvas: HTMLCanvasElement; viewport: V; transform: number[]; pageColors?: { background: string; foreground: string } }): Task;
};

const MAX_DIM = 4096;
const MAX_PIXELS = 16_777_216;

export function renderPdfPage<V extends Viewport, Task>(page: Page<V, Task>, canvas: HTMLCanvasElement, width: number, dark = false, zoom = 1) {
  const viewport = page.getViewport({ scale: width / page.getViewport({ scale: 1 }).width });
  const dpr = window.devicePixelRatio || 1;
  const cap = Math.min(MAX_DIM / viewport.width, MAX_DIM / viewport.height, Math.sqrt(MAX_PIXELS / (viewport.width * viewport.height)));
  const ratio = Math.max(1, Math.min(dpr * Math.max(1, zoom), cap));
  const w = Math.round(viewport.width * ratio);
  const h = Math.round(viewport.height * ratio);
  canvas.width = w;
  canvas.height = h;
  canvas.style.width = viewport.width + 'px';
  canvas.style.height = viewport.height + 'px';
  const task = page.render({ canvas, viewport, transform: [w / viewport.width, 0, 0, h / viewport.height, 0, 0], pageColors: dark ? { background: '#172129', foreground: '#e2e9ec' } : undefined });
  return { viewport, task };
}
