import { defineCollection } from 'astro:content';
import { glob } from 'astro/loaders';
import { z } from 'astro/zod';
import { plates } from './lib/plates';

const work = defineCollection({
  loader: glob({ pattern: '*.mdx', base: './src/content/work' }),
  schema: z.object({
    name: z.string(),            // short name, used in lists and the menu
    title: z.string(),           // the big line on the project page
    description: z.string(),     // for search engines and link previews
    order: z.number(),
    plate: z.enum(plates),       // the 3D object beside the headline
    // The entry on the Work page
    sub: z.string(), say: z.string(),
    big: z.string(), vs: z.string().default(''), what: z.string(),
    drawing: z.string(), caption: z.string(),
    code: z.url().optional(),   // leave out if the code is private
    next: z.string(),            // file name of the next project
    nextName: z.string(), nextButton: z.string(),
  }),
});

const writing = defineCollection({
  loader: glob({ pattern: '*.mdx', base: './src/content/writing' }),
  schema: z.object({
    title: z.string(),
    description: z.string(),
    topic: z.string(),
    date: z.coerce.date(),
    order: z.number(),
    plate: z.enum(plates),       // the 3D object beside the headline
    summary: z.string(),         // the text next to the drawing on the Writing page
    ask: z.string(),             // the question at the end of the post
  }),
});

export const collections = { work, writing };
