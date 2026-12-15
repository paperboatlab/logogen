---
title: How an icon folds
---

# How an icon folds

An icon is one uncut sheet of paper. `src/fold.jl` decides how that sheet folds and how it unfolds; it does not draw anything, it only says where every piece of paper is at each moment `t`, from `t = 0` (the folded parcel) to `t = 1` (the icon at rest). [[ray-tracing]] draws what it computes.

![The unfolding of the four icons, t = 0 on the left, t = 1 on the right](images/unfolding.png)

## The sheet and its creases

The sheet is the unit square with rounded corners (`RADIUS`, 0.2), with y pointing up. A design lists its creases as `(p, q, α)`:

- `p` and `q` are two points on the sheet; the crease is the segment between them. A crease may run from edge to edge, or end on another crease, as the bar of the A ends on the A's two legs. Creases may cross.
- `α` is the angle, in degrees, the crease holds at rest. The side of the crease away from the middle of the sheet tilts by `α`: positive lifts it toward the viewer, negative drops it away.

The point `(0.5, 0.5)` (`ROOT`) lies in one facet. That centre facet never moves, so the icon always faces the screen.

## Facets

`cells(design)` cuts the sheet along each crease in turn. A crease cuts only the facets it actually runs through, which is how one crease can stop at another. What is left are convex, flat facets.

## Rigid folding

`tree(design)` starts at the centre facet and walks outward to every facet that shares an edge lying on a crease. Each facet turns rigidly about the crease it shares with the facet it was reached from: a rotation about that line, composed with its parent's own turn.

Where creases cross, a plain tree would tear the paper: a corner reached by two routes would land in two places. Corners shared by several facets are therefore welded to the average of their positions. The sheet may bend a hair at a crossing; it is never cut.

## Time

`faces(design, t)` gives every facet's corners at time `t`. Crease `k` has the angle

> α + (s · deep − α) · (1 − p(t))

where `deep` is the parcel angle (`FOLDED`, 150°; a design can set its own with `folded`, the A uses 178°), `s` is the crease's fold side (see below) and `p` rises from 0 to 1 with a smooth ease while that crease's stage is on. At `t = 0` every crease is folded to `deep`, and at `t = 1` it is at its rest angle `α`.

The creases open in stages of one or two. With `S` stages, stage `i` takes the slice of `t` from `(i − 1)/S` to `i/S`, so at most two creases move at once, and a design with only two creases opens them one at a time.

## The plan: which side, which order

For each crease `s` says how it folds at `t = 0`:

- `+1` folds toward the viewer, so the crease unfolds from the front;
- `-1` folds away from the viewer;
- `0` starts flat. Only a crease that crosses another may do this: real paper cannot hold two crossing creases deeply folded at once.

`plan(design)` searches every combination of sides and every order of stages, once per design. For each it simulates the unfolding at `t = 0, 0.05, … 0.95` and counts the pairs of facets that pass through each other (`overlaps` tests the triangles of every pair that does not share an edge). The best plan has no overlaps; among the clean ones it prefers, in this order, fewer creases that start flat, fewer folds away from the viewer and fewer stages. Where no plan is clean, the creases that open first are folded less deep until it is; any crease that is not fully deep is then pushed as deep as it will go without overlap. This is why the A's bar, which crosses the legs, folds only part of the way.

A design can pin parts of the plan: `front` lists creases that must fold from the front, and `steps` gives the stages by hand (the J opens its right section first).

## Centring

While the sheet unfolds, the folded piece drifts away from the middle of the tile. `centring` measures that drift (the bounding box of all facets, at 201 values of `t`), chooses the one axis it drifts along most (the A moves vertically, the J horizontally), smooths the offset over `t` (a Gaussian, σ = 0.08), and eases it to exactly zero at `t = 1`. The renderer uses these centred facets (`cfaces`), so the finished icon sits where it was designed.

## What the tests check

`test/runtests.jl` runs, for every design in `DESIGNS`: that the plan's unfolding has no overlap at any of the twenty steps; that the centring offset is zero at `t = 1` and changes smoothly; and that the A centres vertically and the J horizontally.
