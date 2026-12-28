/** Draws an architecture diagram from data/architecture.json as SVG. "wide" is for desktop, "tall" for phones. */
import data from '@data/architecture.json';

type Point = [number, number];
type Part = [id: string, title: string, sub: string, text: string, flag?: string];
const R = 10;
const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');
const g = (n: number) => String(+n.toFixed(2));

function wrap(text: string, width: number, per: number) {
  const lines = [''];
  for (const word of text.split(' ')) {
    const t = `${lines.at(-1)} ${word}`.trim();
    if (t.length * per > width && lines.at(-1)) lines.push(word); else lines[lines.length - 1] = t;
  }
  return lines;
}
function rounded(pts: Point[]) {
  let d = `M${g(pts[0][0])} ${g(pts[0][1])}`;
  for (let i = 1; i < pts.length - 1; i++) {
    const b = pts[i];
    const toward = (p: Point): Point => {
      const n = Math.max(Math.abs(p[0] - b[0]), Math.abs(p[1] - b[1])), r = Math.min(R, n / 2);
      return [b[0] + (p[0] - b[0]) / n * r, b[1] + (p[1] - b[1]) / n * r];
    };
    const [x1, y1] = toward(pts[i - 1]), [x2, y2] = toward(pts[i + 1]);
    d += `L${g(x1)} ${g(y1)}Q${g(b[0])} ${g(b[1])} ${g(x2)} ${g(y2)}`;
  }
  const end = pts.at(-1)!;
  return `${d}L${g(end[0])} ${g(end[1])}`;
}

function draw(kind: 'wide' | 'tall', parts: Part[], spec: any, label: string) {
  const wide = kind === 'wide', [bw, bh, gx, gy] = wide ? [184, 88, 60, 60] : [158, 98, 19, 44];
  const W = wide ? 5 * bw + 4 * gx : 2 * bw + gx, X = (c: number) => c * (bw + gx), Y = (r: number) => 30 + r * (bh + gy);
  const box: Record<string, number[]> = {};
  for (const [k, [c, r]] of Object.entries<Point>(spec.at)) box[k] = [X(c), Y(r), bw, bh];
  const out: string[] = [], pad = wide ? 18 : 8;
  let H = Math.max(...Object.values(box).map((b) => b[1])) + bh + 2;
  for (const [text, c0, r0, c1, r1] of spec.groups ?? []) {
    const x = X(c0) - pad, y = Y(r0) - (wide ? 34 : 30), w = X(c1) + bw + pad - x, h = Y(r1) + bh + (wide && spec.deep ? 42 : 14) - y;
    H = Math.max(H, y + h + 2);
    out.push(`<rect class="zone" x="${g(x)}" y="${g(y)}" width="${g(w)}" height="${g(h)}" rx="16"/><text class="zt" x="${g(x + pad + (spec.shift ? bw / 2 + 10 : 0))}" y="${g(y + (wide ? 22 : 20))}">${esc(text)}</text>`);
    box['@' + text] = [x, y, w, h];
  }
  const side = (ref: string, s: string, off: number): Point => {
    const [x, y, w, h] = box[ref];
    return s === 'r' ? [x + w, y + h / 2 + off] : s === 'l' ? [x, y + h / 2 + off] : s === 't' ? [x + w / 2 + off, y] : [x + w / 2 + off, y + h];
  };
  for (const [a, sa, b, sb, o = {}] of spec.edges) {
    let p = side(a, sa, o.a ?? 0), q = side(b, sb, o.b ?? 0), pts: Point[];
    if (a[0] === '@') p = 'tb'.includes(sa) ? [q[0], p[1]] : [p[0], q[1]];
    if (b[0] === '@') q = 'tb'.includes(sb) ? [p[0], q[1]] : [q[0], p[1]];
    const ha = 'lr'.includes(sa), hb = 'lr'.includes(sb);
    if (o.drop !== undefined) pts = [p, [p[0], p[1] + o.drop], [q[0], p[1] + o.drop], q];
    else if (ha && hb) { const m = (p[0] + q[0]) / 2; pts = Math.abs(p[1] - q[1]) > 1 ? [p, [m, p[1]], [m, q[1]], q] : [p, q]; }
    else if (!ha && !hb) { const m = p[1] + (q[1] - p[1]) * (o.m ?? .5); pts = Math.abs(p[0] - q[0]) > 1 ? [p, [p[0], m], [q[0], m], q] : [p, q]; }
    else pts = [p, ha ? [q[0], p[1]] : [p[0], q[1]], q];
    const k = o.k ?? '', [x0, y0] = pts.at(-2)!, [x1, y1] = pts.at(-1)!, n = Math.max(Math.abs(x1 - x0), Math.abs(y1 - y0)), dx = (x1 - x0) / n, dy = (y1 - y0) / n;
    pts[pts.length - 1] = [x1 - dx * 7, y1 - dy * 7];
    const head = `M${g(x1 - dx * 2)} ${g(y1 - dy * 2)}L${g(x1 - dx * 11 - dy * 5)} ${g(y1 - dy * 11 + dx * 5)}L${g(x1 - dx * 11 + dy * 5)} ${g(y1 - dy * 11 - dx * 5)}Z`;
    out.push(`<path class="e ${k}" d="${rounded(pts)}"/><path class="h ${k}" d="${head}"/>`);
    if (o.t) out.push(`<text class="et" x="${g((pts[1][0] + pts.at(-2)![0]) / 2 + (o.tx ?? 0))}" y="${g(pts[1][1] + (o.ty ?? -8))}" text-anchor="middle">${esc(o.t)}</text>`);
  }
  parts.forEach(([k, title, sub, , f = ''], i) => {
    if (!box[k]) return;
    const [x, y] = box[k], inner = bw - (wide ? 30 : 22), lx = x + (wide ? 15 : 11), mine = f.includes('mine');
    const t = wrap(title, inner - (mine ? 14 : 0), 8.1), s = wrap(sub, inner, 6.5), ty = y + (bh - (t.length * 19 + s.length * 17)) / 2 + 14;
    const row = (v: string, yy: number) => `<tspan x="${g(lx)}" y="${g(yy)}">${esc(v)}</tspan>`;
    out.push(`<g class="part ${f}" data-part="${i}"><rect x="${g(x)}" y="${g(y)}" width="${bw}" height="${bh}" rx="10"/>${mine ? `<circle class="mine" cx="${g(x + bw - 14)}" cy="${g(y + 14)}" r="4.5"/>` : ''}<text class="pt">${t.map((v, j) => row(v, ty + j * 19)).join('')}</text><text class="ps">${s.map((v, j) => row(v, ty + t.length * 19 + j * 17)).join('')}</text></g>`);
  });
  const edge = wide ? 20 : 9;
  return `<svg class="${kind}" viewBox="${-edge} -6 ${W + 2 * edge} ${g(H + 8)}" role="group" aria-label="${esc(label)}">${out.join('')}</svg>`;
}

export function architecture(id: string) {
  const d = (data as any)[id];
  if (!d) throw new Error(`No diagram called "${id}" in data/architecture.json`);
  return { parts: d.parts as Part[], wide: draw('wide', d.parts, d.wide, d.label), tall: draw('tall', d.parts, d.tall, d.label) };
}
