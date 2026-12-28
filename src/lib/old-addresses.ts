/** Addresses from the previous site, and where each one goes now. GitHub Pages can't redirect, so each gets a small page that does. */
const post = (s: string) => `/writing/${s}/`;
const server = post('what-an-llm-server-does-to-a-gpu'), training = post('why-distributed-training-waits-on-the-network');
const time = post('reading-gpu-power-in-time-and-frequency'), grid = post('when-data-centers-and-the-grid-share-control');
export const pages: Record<string, string> = {
  projects: '/work/', experience: '/experience/', hackathons: '/experience/#hackathons', blogs: '/writing/', publications: '/writing/#papers', cv: '/resume.pdf',
};
export const blogs: Record<string, string> = {
  'blog-01-llm-inference-prefill-decode': server, 'blog-02-serving-workload-power-demand': time, 'blog-03-modeling-inference-power-traces': server,
  'blog-04-distributed-training-parallelism': training, 'blog-05-all-reduce-gradient-exchange': training, 'blog-06-synchronized-gpu-power-swings': time,
  'blog-07-time-frequency-domain-power': time, 'blog-08-ai-datacenter-grid-coordination': grid, 'blog-09-openg2g-simulation-platform': grid,
  'blog-10-coordinating-inference-with-the-grid': grid, 'blog-11-ai-choices-grid-flexibility': grid,
};
export const forward = (to: string, site: URL) => new Response(`<!doctype html><html lang="en"><head><meta charset="utf-8"><title>This page has moved</title><meta http-equiv="refresh" content="0;url=${to}"><link rel="canonical" href="${new URL(to, site).href}"><meta name="robots" content="noindex"></head><body><p>This page has moved. <a href="${to}">Go to the new one.</a></p></body></html>`, { headers: { 'Content-Type': 'text/html' } });
