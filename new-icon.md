# New icon

A new icon is one new design; the rest of the program loops over the list. The example is a V, which is not an icon of any app.

## Design

The V needs two creases that meet at the bottom edge. Both lift their far side by 34°:

```.jl
(name = "V", bg = ("#e9c46a", "#b5832a"), creases = [
    ((0.12, 1.0), (0.5, 0.0), 34),
    ((0.5, 0.0), (0.88, 1.0), 34)])
```

These are its creases, its three facets with the tree, and the icon as the preview draws it:

![The V: creases, facets and tree, flat-shaded icon](images/v.svg)

Rules for the creases:

- A crease runs from edge to edge, or ends on another crease.
- The sheet's centre lies inside a facet and not on a crease. That facet stays still.
- The angles are large enough to separate the facets. The four icons use 26° to 34° for the strokes of the letter and 13° for the A's bar.
- Few creases. The search for a plan grows fast with their number.

The first colour is the tile's top left and the lighter one, the second its bottom right. No other app has the same colour.

Four more keys are optional. They go between `bg` and `creases`:

| Key | Value | Used by |
| --- | --- | --- |
| `light` | the light's place, such as `(-0.15, 1.05, 0.55)` | the A, so that its legs are lit alike |
| `folded` | the parcel's fold angle in degrees, instead of 150 | the A, with 178 |
| `front` | the creases that must fold to the front, such as `[1]` | the J |
| `steps` | the stages, such as `[[1], [2]]` | the J |

## Preview

Add the design at the end of `DESIGNS` in `src/fold.jl`, then run

```sh
julia src/fold.jl
```

The V is the last row of `out/preview.html`. Its paper should stay joined at all five moments, and the letter should be readable at 32 px. If not, change the creases and run it again.

## Tests

```sh
julia --project=. -e 'using Pkg; Pkg.test()'
```

The tests now include the V. For it, the search finds a plan without overlap: crease 2 opens first, from the front, then crease 1 from behind. If the first test fails for a design, no clean plan was found. A shorter crease, a smaller `folded` or a different place can help.

## Render

```sh
julia -t auto src/render.jl V 768 96 9
```

This writes `out/png/v.png`, the nine frames `v-01.png` to `v-09.png`, and the page `out/v.html`.

![The V unfolding in nine frames](images/v-unfolding.png)

![The finished V at 512 px](images/v.png)

The last step is to add the V to `out/png/` in Git together with the changed `src/fold.jl`, and to the table in the [Introduction](index.md).
