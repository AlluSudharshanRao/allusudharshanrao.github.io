/** Everything a project page or post can use without importing it. */
import Architecture from '../Architecture.astro';
import Drawing from '../Drawing.astro';
import Columns from './Columns.astro';
import Figure from './Figure.astro';
import Flow from './Flow.astro';
import Intro from './Intro.astro';
import Lead from './Lead.astro';
import Lede from './Lede.astro';
import Links from './Links.astro';
import Mark from './Mark.astro';
import Note from './Note.astro';
import Point from './Point.astro';
import Result from './Result.astro';
import Side from './Side.astro';
import Step from './Step.astro';
export const forPosts = { Drawing, Figure, Lede };
export const forProjects = { Architecture, Drawing, Columns, Figure, Flow, Intro, Lead, Links, Mark, Note, Point, Result, Side, Step };
