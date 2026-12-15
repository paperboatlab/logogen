---
title: Run logogen
---

# Run logogen

logogen needs [Julia](https://julialang.org/downloads/) 1.11 and ImageMagick 7 (the `magick` command, which turns the ray tracer's raw output into PNG). It has no other dependencies. Run every command from the repository's root.

## Check the folds

```sh
julia --project=. -e 'using Pkg; Pkg.test()'
```

This takes about a minute and a half, nearly all of it the search for each icon's fold plan. It checks that no icon's paper passes through itself while it unfolds, that the centring is smooth, and that the ray tracer draws every icon (a tiny render, no files written). Pull requests run the same command, see `.github/workflows/ci.yml`.

## Preview the folds without ray tracing

```sh
julia src/fold.jl
```

Writes `out/preview.html`: each app flat-shaded at five points of its unfolding, from a three-quarter view and at 64 and 32 px. It takes about a minute, almost all of it the search for each icon's fold plan, which every command below repeats. Use it first when you change a design: it shows a bad fold long before a render would.

## Render one app

```sh
julia -t auto src/render.jl Simplicial 512 96 9
```

The arguments are the app's name (as in `DESIGNS`), the icon's size in pixels, the samples per pixel, and the number of unfolding frames; all four after the name are optional (512, 96 and 9 are the defaults, and the name defaults to Articula). It writes `out/png/simplicial.png`, `out/png/simplicial-01.png` to `-09.png` and `out/simplicial.html`. `-t auto` lets Julia use every core, which matters: the work is split by image row.

## Render every app

```sh
julia -t auto src/render.jl all 768 96 9
```

Draws all four apps, then writes `out/review.html`. This is how the committed pictures are made. On a machine with 20 threads it takes about five minutes; the time grows with the square of the size and in proportion to the samples. A smaller trial, `all 256 32 9`, takes about a minute and a half, most of it that search.

Stop a render with {kbd}`Ctrl C`. A render that is stopped leaves a half-written `.pam` file beside the PNG it was making; delete it.

## What a render writes, and where

Everything goes under `out/`, next to `src/`; the program creates the folders. Nothing is read from outside the repository and nothing is written outside `out/`. The pictures are repeatable: the same command on the same version of Julia gives the same pixels, whatever the number of threads, because every row of the image has its own random sequence ([[ray-tracing]] has the details).
