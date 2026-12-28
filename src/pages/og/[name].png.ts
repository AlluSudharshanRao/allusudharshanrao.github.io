/** Pictures shown when a page is shared. Made for every page, project and post when the site is built. */
import type { APIRoute } from 'astro';
import { getCollection } from 'astro:content';
import { readFile } from 'node:fs/promises';
import { Resvg } from '@resvg/resvg-js';
import satori from 'satori';
import live from '@data/live-h100.json';
import { site } from '@/lib/site';

export async function getStaticPaths() {
  const work = await getCollection('work'), posts = await getCollection('writing');
  const page = (name: string, title: string, kind: string) => ({ params: { name }, props: { title, kind } });
  return [
    page('home', 'I build ML systems and infrastructure.', ''), page('about', 'I work on the systems between a model and the hardware it runs on.', 'About'),
    page('experience', 'Where I’ve worked, and what I built there.', 'Experience'),
    page('work', 'Four projects, each a different layer of an ML system.', 'Work'), page('writing', 'What I find when I measure ML systems, written down.', 'Writing'), page('icon', '', ''),
    ...work.map((w) => page(`work-${w.id}`, w.data.title, w.data.name)), ...posts.map((p) => page(`writing-${p.id}`, p.data.title, 'Writing')),
  ];
}
const font = (f: string) => readFile(`node_modules/@fontsource/${f}`);
const line = (from: number, to: number, W: number, H: number) => 'M' + live.power.filter(([t]) => t >= from && t <= to).map(([t, w]) => `${((t - from) / (to - from) * W).toFixed(1)} ${(H - 6 - (w - 70) / 880 * (H - 12)).toFixed(1)}`).join('L');
const el = (type: string, style: object, children?: unknown, more = {}) => ({ type, props: { style, children, ...more } });

export const GET: APIRoute = async ({ params, props }) => {
  if (params.name === 'icon') {
    const icon = (await readFile('public/favicon.svg', 'utf8')).replace(' rx="7"', '');
    return new Response(new Uint8Array(new Resvg(icon, { fitTo: { mode: 'width', value: 180 } }).render().asPng()), { headers: { 'Content-Type': 'image/png' } });
  }
  const trace = `data:image/svg+xml;base64,${Buffer.from(`<svg xmlns="http://www.w3.org/2000/svg" width="1200" height="210" viewBox="0 0 1200 210"><path d="${line(74, 90, 1200, 210)}" fill="none" stroke="#f58a45" stroke-width="5" stroke-linejoin="round"/></svg>`).toString('base64')}`;
  const card = el('div', { display: 'flex', flexDirection: 'column', justifyContent: 'space-between', width: 1200, height: 630, background: '#131012', color: '#f6f0ea', fontFamily: 'Sans' }, [
    el('div', { display: 'flex', flexDirection: 'column', padding: '64px 72px 0' }, [
      el('div', { display: 'flex', fontSize: 30, color: '#b5aaa2' }, [site.name, props.kind ? ` / ${props.kind}` : ''].join('')),
      el('div', { display: 'flex', fontFamily: 'Grotesk', fontSize: props.title.length > 48 ? 66 : 80, lineHeight: 1.05, letterSpacing: '-0.035em', marginTop: 28, maxWidth: 1020 }, props.title),
    ]),
    el('img', { width: 1200, height: 210, marginBottom: 28 }, undefined, { src: trace, width: 1200, height: 210 }),
  ]);
  const svg = await satori(card as any, { width: 1200, height: 630, fonts: [
    { name: 'Grotesk', data: await font('space-grotesk/files/space-grotesk-latin-500-normal.woff'), weight: 500 }, { name: 'Sans', data: await font('ibm-plex-sans/files/ibm-plex-sans-latin-400-normal.woff'), weight: 400 }] });
  return new Response(new Uint8Array(new Resvg(svg).render().asPng()), { headers: { 'Content-Type': 'image/png' } });
};
