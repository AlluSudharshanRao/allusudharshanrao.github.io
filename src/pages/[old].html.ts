import type { APIRoute } from 'astro';
import { pages, forward } from '@/lib/old-addresses';
export const getStaticPaths = () => Object.entries(pages).map(([old, to]) => ({ params: { old }, props: { to } }));
export const GET: APIRoute = ({ props, site }) => forward(props.to, site!);
