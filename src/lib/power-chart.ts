import { gridLines, n1, pathOf, range, svg, ticks } from './chart';
type Series = { name: string; points: number[][] };
/** Watts over time. */
export function powerLine(wide: boolean, o: { series: Series[]; H: number[]; top: number; end: number; at: number[]; gap?: number; limit?: number; label: string }) {
  const W = wide ? 760 : 350, H = wide ? o.H[0] : o.H[1], L = 46, B = 26;
  const X = (t: number) => L + Math.max(0, Math.min(t, o.end)) / o.end * (W - L - 6), Y = (v: number) => H - B - v / o.top * (H - B - 26);
  return svg(wide, W, H, o.label, gridLines(range(0, o.top, o.gap ?? 200), Y, L, W - 6)
    + o.series.map((s) => `<path class="${s.name}" d="${pathOf(s.points.map(([t, v]) => [X(t), Y(v)]))}"/>`).join('')
    + (o.limit ? `<path class="ref" stroke-dasharray="5 5" d="M${L} ${n1(Y(o.limit))}H${W - 6}"/>` : '')
    + ticks(o.at, X, H - 5, (t) => `${t}${t === o.at.at(-1) ? ' s' : ''}`) + `<text x="${L}" y="12">Watts</text>`);
}
/** Share of the swing at each speed, up to five times a second. */
export function spectrum(wide: boolean, hz: number[], share: number[], label: string) {
  const W = wide ? 760 : 350, H = 200, L = 46, B = 26, w = Math.max(1.5, (W - L) / hz.length - 1.5), X = (f: number) => L + f / 5 * (W - L - 6), Y = (v: number) => H - B - v / 60 * (H - B - 26);
  return svg(wide, W, H, label, gridLines([0, 20, 40, 60], Y, L, W - 6, '%')
    + hz.map((f, i) => (f > 4.97 ? '' : `<rect class="o" x="${n1(X(f) - w / 2)}" y="${n1(Y(share[i] * 100))}" width="${n1(w)}" height="${n1(Math.max(.5, H - B - Y(share[i] * 100)))}"/>`)).join('')
    + ticks(wide ? [0, 1, 2, 3, 4, 5] : [0, 1, 2, 3, 5], X, H - 5, (f) => `${f}${f === 5 ? ' per second' : ''}`) + `<text x="${L}" y="12">Share of the swing at each speed</text>`);
}
