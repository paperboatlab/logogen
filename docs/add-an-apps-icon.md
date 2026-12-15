---
title: Add an app's icon
---

# Add an app's icon

A new app's icon is one new entry in the list `DESIGNS` in `src/fold.jl`. The rest follows from it: the tests, the preview and the renderer all loop over that list.

## 1. Choose the colours

A tile is a diagonal gradient between two colours, the lighter at the top left and the deeper at the bottom right. Give them as two hex strings, for example `("#e9c46a", "#b5832a")`. Choose the app's own colour; [[brand-rules]] says how the colours are meant to relate.

## 2. Design the creases

Think of the initial as lines across the unit square, with `(0, 0)` at the bottom left and `(1, 1)` at the top right. Each crease is `(p, q, α)`: its two ends and the angle it rests at, in degrees ([[how-an-icon-folds]] has the details).

- Run the creases from one edge of the sheet to another, or end one on another crease, as the A's bar ends on its legs.
- A positive angle lifts the side away from the middle toward the viewer, a negative angle drops it. Angles of 26 to 34 degrees read well; fewer disappear at small sizes.
- The sheet's centre, `(0.5, 0.5)`, ends up in the facet that never moves, so keep it inside a facet, not on a crease.
- Use few creases. The S has three, the J two, the M four, the A five.

For example, a V of two creases that meet at the bottom edge:

```julia
(name = "V", bg = ("#e9c46a", "#b5832a"), creases = [
    ((0.12, 1.0), (0.5, 0.0), 34),
    ((0.5, 0.0), (0.88, 1.0), 34)])
```

![A V made of two creases, unfolding from the parcel on the left](images/example-v.png)

(This V is only an example: it is not one of the apps.)

## 3. Add it to the list

Add the entry at the end of `DESIGNS`, after Malachite's. The tests refer to the A and the J by their place in the list, so do not insert a design before them.

A design may also carry, after `bg` and before `creases`:

| Key | Use |
| --- | --- |
| `folded` | the angle of the parcel at `t = 0`, in degrees (default 150): deeper for a design whose creases need more room, as the A's 178 |
| `light` | the light's position, `(x, y, z)`, for an icon that needs its own, as the A's top light |
| `front` | the creases that must fold from the front, by their place in `creases` |
| `steps` | the order the creases open, by hand: `[[1], [2]]` opens the first crease, then the second |

## 4. Look at it flat

```sh
julia src/fold.jl
```

Open `out/preview.html`. Your icon is a new row, shown at five points of its unfolding: the paper should stay joined, the initial should be readable at the last point, and the picture at 32 px should still show it. Change the creases and run it again until it does.

## 5. Run the tests

```sh
julia --project=. -e 'using Pkg; Pkg.test()'
```

The tests now cover your design too. If the fold search finds no plan without overlap, change a crease: a shorter crease, a smaller angle, or a different place.

## 6. Render it

```sh
julia -t auto src/render.jl V 768 96 9
```

This writes `out/png/v.png` (the icon, named for the lowercase name) and `out/png/v-01.png` to `-09.png`, the unfolding. Look at `out/v.html` and judge it at 256, 128, 64 and 32 px on light and on dark. Then render the whole set once with `all` so that every picture comes from the same version of the program ([[run-logogen]]).

## 7. Commit

Commit `src/fold.jl` and the new pictures in `out/png/`, and mention the new app in [[what-logogen-makes]].
