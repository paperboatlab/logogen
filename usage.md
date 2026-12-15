# Usage

## Installation

The program needs [Julia](https://julialang.org/downloads/) 1.11 and ImageMagick 7, whose command is `magick`. There are no packages to install. All commands run in a terminal, from the repository's root.

## First run

Start with [main.jl](main.jl): open this folder in Julix, open the file and press **Run**. It makes one icon, a V, from its creases to the PNG files, and shows every stage. It needs no ImageMagick, and neither do the cells in these notes: Julix and Malachite run them in their own Julia. [New icon](new-icon.md) explains the settings.

## Commands

| Command | Result | Time |
| --- | --- | --- |
| `julia --project=. -t auto main.jl` | the V, in `out/main/v/` | under 1 min |
| `julia src/fold.jl` | `out/preview.html`: every design flat-shaded at five moments, from the side, and at 64 and 32 px | 1 min |
| `julia -t auto src/render.jl Julix 768 96 9` | one app: its icon, its frames, `out/julix.html` | 1 min |
| `julia -t auto src/render.jl all 768 96 9` | all apps and `out/review.html` | 4 min |
| `julia -t auto scripts/figures.jl` | the pictures of these notes, in `images/` | 3 min |
| `julia --project=. -e 'using Pkg; Pkg.test()'` | the tests | 3 min |

The times are from a computer with 20 threads. A large part of each is the plan search, which every command repeats.

The arguments of `render.jl` are the app's name or `all`, the icon's size in pixels, the samples per pixel and the number of frames. Without them it draws Articula at 512 px with 96 samples and 9 frames; `all` starts from 768 px. For a quick look, 256 px and 16 samples are enough. `-t auto` gives Julia all cores.

The program reads nothing outside the repository and writes only to `out/`, and `figures.jl` to `images/`. A render that is stopped with Ctrl C can leave a `.pam` file beside its PNG; it can be deleted.

`figures.jl` uses the pictures in `out/png/` for the rows that show all apps. After a change to a design, run `render.jl` first.

## Settings

The settings are constants at the top of [src/fold.jl](src/fold.jl) and [src/render.jl](src/render.jl).

| Setting | Value | Effect | Chapter |
| --- | --- | --- | --- |
| `RADIUS` | 0.2 | the sheet's corner radius | [Geometry](geometry.md) |
| `FOLDED` | 150 | the parcel's fold angle, in degrees | [Unfolding](unfolding.md) |
| `SCALE` | 0.62 | the sheet's side, as a share of the picture | [Scene](ray-tracing/scene.md) |
| `TILE_HALF`, `TILE_R` | 0.46, 0.22 | the tile's half width and corner radius | [Scene](ray-tracing/scene.md) |
| `LIFT` | 0.018 | the height of the paper above the tile | [Scene](ray-tracing/scene.md) |
| `LPOS`, `LRAD` | (−0.5, 0.95, 0.55), 0.14 | the light's place and size; a larger ball gives softer shadows | [Light](ray-tracing/light.md) |
| `AMB` | 0.30 | the ambient share; more is flatter | [Light](ray-tracing/light.md) |
| `REACH` | 0.4 | how far an occlusion ray looks | [Light](ray-tracing/light.md) |
| `ROLL` | 0.025 | the half width of a rolled crease | [Light](ray-tracing/light.md) |
| `BLUR`, `DROP`, `DARK` | 0.04, 0, 0.22 | width, offset and depth of the shadow on the tile | [Tile](ray-tracing/tile.md) |
| `GRAIN` | 0.035 | the strength of the grain; 0 turns it off | [Output](output.md) |

## Tests

`test/runtests.jl` checks for every design that

- no facet passes through another at any of the 20 moments the search uses,
- the centring ends at zero and has no jumps,
- a small render covers the tile and shows paper, the same seed gives the same picture, and the parcel looks different from the icon.

It also checks that the A is centred vertically and the J horizontally, that the pictures under the cells are valid PNG files, that `main.jl` runs from start to end, and that the cells of these notes work: for each note it starts a new Julia and runs the cells from top to bottom. GitHub runs the tests for every pull request and on `main` (`.github/workflows/ci.yml`).
