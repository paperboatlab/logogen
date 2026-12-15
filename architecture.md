# Architecture

The program is two files. [src/fold.jl](src/fold.jl) computes where every piece of paper is at a moment `t`, from 0 (the parcel) to 1 (the icon). [src/render.jl](src/render.jl) includes it and turns one such moment into a picture. The first file knows nothing about light or pixels, and the second nothing about creases except where they lie.

## Stages

Each box is a function and what it returns, except the first, which is the input.

![The stages from a design to the PNG files](diagrams/architecture.diagram.svg)

| Function | Takes | Returns | Chapter |
| --- | --- | --- | --- |
| `cells` | the design | the facets: convex polygons on the flat sheet | [Geometry](geometry.md) |
| `tree` | the design | the facets, the centre facet, and for each other facet its parent and its crease | [Folding](folding.md) |
| `plan` | the design | a fold side per crease and the stages in which the creases open | [Unfolding](unfolding.md) |
| `faces` | the design, `t` | the corners of every facet in space | [Folding](folding.md) |
| `cfaces` | the design, `t` | the same corners, moved to stay centred in the tile | [Unfolding](unfolding.md) |
| `paper` | the design, `t` | a `Paper`: triangles, facet normals, crease lines, the outline from above | [Scene](ray-tracing/scene.md) |
| `render` | the design, `t`, a size, samples per pixel | a 5 × size × size array: linear red, green, blue, alpha, share of paper | [Ray tracing](ray-tracing/index.md) |
| `save` | that array, a path | a PNG file | [Output](output.md) |
| `page`, `review` | the PNG files | an HTML page | [Output](output.md) |

`main` runs the chain for one app and `render_all` for every app: once at `t = 1` for the icon, then once per frame.

## Cache

Two results are computed once per design and kept for the rest of the run, both under the design's name:

- `PLANS` keeps the plan. Its search is the slowest part of the folding.
- `CENTRING` keeps the centring offset as a function of `t`.

Everything else is computed again for each picture. Because the key is the name, a design changed inside a running Julia session keeps its old plan; start Julia again, as the commands in [Usage](usage.md) do.

## Parallelism

`render` splits the picture by rows over Julia's threads. The rows share the `Paper`, which no row changes, and each row writes only its own part of the array. The folding, the plan search and the PNG writing run on one thread.

## Repeatability

The same command gives the same pixels, whatever the number of threads. Randomness is used in two places, and both have a fixed seed:

```.jl
Threads.@threads for j in 1:px
    rng = Xoshiro(seed + j)
```

Row `j` draws from its own generator, seeded with 7 + `j`, so it does not matter which thread takes it or when. `save` uses one generator with seed 11 for the grain. Julia does not promise the same random numbers in another version, so the pixels may change with Julia. The bytes of a PNG also change between runs, because ImageMagick writes the time into it.

## Source

Both files whole. Malachite shows them as run cards; a run there only loads the functions and draws nothing.

![[src/fold.jl]]

![[src/render.jl]]
