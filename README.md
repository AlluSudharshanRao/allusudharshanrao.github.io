# My portfolio site

The source of https://sudharshanraoallu.com. It's a static site built with [Astro](https://astro.build).

## Run it

You need Node 24.

```sh
npm install
npm run dev       # http://localhost:4321, updates as you edit
npm run build     # checks types, then builds into dist/
npm run preview   # serves dist/
npm test          # links, accessibility, phone widths, no JavaScript, quick menu, cards fit on one screen
npm run speed     # Lighthouse on a simulated phone, with preview running on port 4321
```

The tests use the Chrome on your computer. Set `CHROME` to its path if they can't find it.

## Where things are

| What | Where |
|---|---|
| Name, email, links | `src/lib/site.ts` |
| Landing, About | `src/pages/index.astro`, `src/pages/about.astro` |
| Skills on About | `src/lib/skills.ts` |
| Experience | `src/pages/experience.astro` |
| Projects | `src/content/work/*.mdx` |
| Posts | `src/content/writing/*.mdx` |
| LinkedIn posts and papers | `data/linkedin-posts.json`, `data/papers.json` |
| Resume | `public/resume.pdf` (replace the file, keep the name) |
| Charts and demos | `src/components/charts/` |
| Homepage layers | `src/components/Stack.astro`, pictures in `public/stack/` |
| Object beside a headline | `plate` at the top of a project or post, names in `src/lib/plates.ts`; `src/components/Intro.astro`, pictures in `public/objects/` |
| Homepage background | `src/styles/landing.css`, pictures in `public/racks/` |
| Line drawings | `src/drawings/` |
| Architecture diagrams | `data/architecture.json`, drawn by `src/lib/architecture.ts` |
| Forwards from the old site | `src/lib/old-addresses.ts` |

## Add a project

1. Copy a file in `src/content/work/`. Its name becomes the address: `my-project.mdx` is `/work/my-project/`.
2. Change the fields at the top. `order` is its place on the Work page, and `next` is the project linked at the end. Leave out `code` if the repository is private.
3. Add a drawing at `src/drawings/work-<drawing>.svg`, where `<drawing>` is the `drawing` field.
4. For an architecture diagram, add an entry to `data/architecture.json` and use `<Architecture id="..." first={0} />`. `first` is the part that's open at the start.

The Work page, quick menu, sitemap and link preview pick it up on their own. The headline on the Work page says "Four projects", so change that too.

## Add a post

Copy a file in `src/content/writing/`, change the fields at the top (`plate` picks the 3D object beside the headline), and add a drawing at `src/drawings/post-<file name>.svg`. Charts are imported at the top of the file. The building blocks in `src/components/prose/` need no import.

## Update the data

Every chart reads a file in `data/` when the site is built, so changing the file changes the chart. Numbers in the text don't change on their own, so check those too.

The scripts in `data-src/` made most of these files from the raw recordings. The recordings are large and not in this repository. Each script says at the top what it needs.

| Data | Comes from |
|---|---|
| `live-h100`, `requests-h100`, `post-server`, `post-time` | My recordings of H100 GPUs running Llama 3.1 8B or a test load |
| `blind-tests`, `error-by-size` | The simulator's 42 blind tests |
| `jobdx-run`, `jobdx-results`, `post-verifier` | A recorded JobDx run and its evaluation |
| `search` | Results in the retrieval repository |
| `post-openg2g` | Tables 6 and 8a of the OpenG2G paper (arXiv 2605.05519). Not my results |

The ring steps and the sketch of a slow GPU in the training post are explanations, not measurements, and the page says so.

## Change the 3D pictures

The 3D objects are renders made by a small path tracer in `art/`. It needs a computer with a graphics card, Chrome, and Python with Pillow.

```sh
python art/data.py                    # the fins and the marks on the server, from the recordings in data/
node art/render.mjs 01234 1280 400    # draws the homepage's plates into art/out, a few minutes. 0 is the GPU, 4 the agents
python art/cut.py                     # cuts them to size into public/stack
```

The objects and their colors are in `art/scene.glsl`. For a quick look while editing, render one plate with fewer samples: `node art/render.mjs 0 1080 64`.

The objects beside the headlines on the other pages move, so they are drawn one piece at a time, with brighter light. `art/pieces.mjs` draws the pieces. `art/pieces.py` (also needs numpy) cuts them to size into `public/objects/` and writes `data/objects.json`. The order and timing of each move are at the top of that file, and the moves themselves are in `src/styles/base.css`.

```sh
for o in agents racks platform gpu llm-serving search network pages; do node art/pieces.mjs $o 1600 500 art/out/pieces; done   # about 15 minutes
python art/pieces.py                  # to redo one object: python art/pieces.py art/out/pieces gpu
```

An object plays once when its page opens, in under five seconds, and again when someone points at it or taps it. Visitors who asked their device for less motion get the finished picture.

The server racks in the background are made the same way. The dark theme uses the glossy version, the light theme the matte one. `art/racks.py` also needs numpy.

```sh
node art/racks.mjs dark-gloss 3200 1708 340 art/out/racks-dark.png
node art/racks.mjs light 3200 1708 240 art/out/racks-light.png
python art/racks.py
```

The GPU's fins and the marks on top of the server are real data. Everything else in the pictures is illustration. The page doesn't present any of it as a chart.

## Deploy

A push to `main` builds, tests and publishes the site (`.github/workflows/deploy.yml`). If a test fails, the live site stays as it was. This needs Settings > Pages > Source set to "GitHub Actions" once.
