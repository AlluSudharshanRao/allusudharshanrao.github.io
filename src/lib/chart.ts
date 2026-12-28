/** Small helpers for charts drawn as SVG when the site is built. */
export const range = (a: number, b: number, step = 1) => Array.from({ length: Math.floor((b - a) / step) + 1 }, (_, i) => a + i * step);
export const n1 = (v: number) => v.toFixed(1);
export const pathOf = (pts: [number, number][]) => 'M' + pts.map(([x, y]) => `${n1(x)} ${n1(y)}`).join('L');
/** Horizontal lines with their labels. */
export const gridLines = (values: number[], Y: (v: number) => number, L: number, R: number, unit = '') =>
  values.map((v) => `<path class="g" d="M${L} ${n1(Y(v))}H${R}"/><text x="${L - 8}" y="${n1(Y(v) + 5)}" text-anchor="end">${v}${unit}</text>`).join('');
/** Labels along the bottom. The first and last stay inside the chart. */
export const ticks = (values: number[], X: (v: number) => number, y: number, text: (v: number) => string) =>
  values.map((v, i) => `<text x="${n1(X(v))}" y="${y}" text-anchor="${i === 0 ? 'start' : i === values.length - 1 ? 'end' : 'middle'}">${text(v)}</text>`).join('');
/** Every chart is drawn twice, so text stays readable on phones. CSS shows one of them. */
export const svg = (wide: boolean, W: number, H: number, label: string, body: string) =>
  `<svg class="${wide ? 'wideonly' : 'tallonly'}" viewBox="0 0 ${W} ${H}" role="img" aria-label="${label}">${body}</svg>`;
export const both = (draw: (wide: boolean) => string) => draw(true) + draw(false);
