# logogen

logogen folds and ray-traces the app icons of [Paperboat](https://github.com/paperboatlab/paperboat): one square sheet of paper per app, creased so that the folds spell the app's initial, drawn on a coloured tile at any size, with the frames of the sheet unfolding from a folded parcel. It is a Julia program that uses only the standard library. It does not make the Paperboat logo, the boat, which is made elsewhere.

**Docs:** [`docs/`](docs/index.md) is a Malachite hub of plain Markdown notes: what logogen makes, how to run it, how an icon folds, the ray tracing, how to add an app's icon, and the brand rules it follows.

![The four app icons: S, J, A and M](docs/images/icons.png)

## Layout

```text
src/fold.jl      the designs (DESIGNS), the folding and the unfolding plan
src/render.jl    the ray tracer: pictures and pages
test/            the fold and render checks
docs/            the manual, a Malachite hub
out/png/         the icons and their unfolding frames, as rendered
```

## Run

You need Julia 1.11 and ImageMagick 7 (the `magick` command). From a checkout:

```sh
julia -t auto src/render.jl all 768 96 9          # every icon → out/png/ and out/review.html (about 5 minutes)
julia -t auto src/render.jl Simplicial 512 96 9   # one app: its icon, its 9 frames and out/simplicial.html
julia src/fold.jl                                 # a flat-shaded preview of every fold → out/preview.html
```

## Check

```sh
julia --project=. -e 'using Pkg; Pkg.test()'
```

## CI

| Check | What it runs | `main` |
| --- | --- | --- |
| ci | the tests, on Linux, with Julia 1.11 | [![ci](https://github.com/paperboatlab/logogen/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/paperboatlab/logogen/actions/workflows/ci.yml?query=branch%3Amain) |

## Licence

GNU General Public License version 3 only (see [LICENSE](LICENSE)).
