import type { APIRoute } from 'astro';
import { blogs, forward } from '@/lib/old-addresses';
export const getStaticPaths = () => Object.entries(blogs).map(([old, to]) => ({ params: { old }, props: { to } }));
export const GET: APIRoute = ({ props, site }) => forward(props.to, site!);
