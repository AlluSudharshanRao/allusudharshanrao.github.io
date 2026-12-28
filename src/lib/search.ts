import d from '@data/search.json';
const names = ['1,024', '2,048', '4,096', 'All 8.8M'];
/** The four settings I measured, ready to show. */
export const settings = d.speed.map((s, i) => ({ name: names[i], qps: s.qps, ms: `${s.p95_ms < 100 ? s.p95_ms.toFixed(1) : s.p95_ms.toFixed(0)} ms`, found: `${(Math.floor(s.recall * 1000 + .5) / 10).toFixed(1)}%`, mrr: s.mrr.toFixed(3) }));
