import { defineCollection, z } from 'astro:content';
import { glob } from 'astro/loaders';

const charter = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/charter' }),
  schema: z.object({
    title: z.string(),
    version: z.string(),
    order: z.number().default(0),
  }),
});

const reports = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/reports' }),
  schema: z.object({
    title: z.string(),
    date: z.string(),
    category: z.string(),
    speaker: z.string().default('SJAI 本科生 / DRSL 成员'),
    publicName: z.boolean().default(false),
    paperUrl: z.string().optional(),
    slidesUrl: z.string().optional(),
    summary: z.string(),
    tags: z.array(z.string()).default([]),
    sample: z.boolean().default(false),
  }),
});

const publications = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/publications' }),
  schema: z.object({
    title: z.string(),
    venue: z.string(),
    year: z.number(),
    type: z.enum(['paper', 'patent', 'software', 'award']),
    typeLabel: z.string(),
    authors: z.string().optional(),
    note: z.string().optional(),
    link: z.string().optional(),
    bibtex: z.string().optional(),
    tags: z.array(z.string()).default([]),
    order: z.number().default(0),
  }),
});

const milestones = defineCollection({
  loader: glob({ pattern: '**/*.md', base: './src/content/milestones' }),
  schema: z.object({
    date: z.string(),
    title: z.string(),
    description: z.string(),
    order: z.number().default(0),
  }),
});

export const collections = { charter, reports, publications, milestones };
