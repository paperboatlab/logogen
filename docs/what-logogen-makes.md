---
title: What logogen makes
---

# What logogen makes

For each app, logogen makes a set of pictures from one description: the app's tile colours and its creases.

| File | What it is |
| --- | --- |
| `out/png/<app>.png` | the finished icon, a square PNG (768 px in the pictures kept in this repository) |
| `out/png/<app>-01.png` to `-09.png` | the unfolding, half the icon's size: frame 1 is the folded parcel, frame 9 the icon |
| `out/<app>.html` | one app's page: the unfolding as a slider and a loop, and the icon from 256 down to 32 px on light and dark grounds |
| `out/review.html` | the same for every app at once |
| `out/preview.html` | a quick flat-shaded check of the folds, with no ray tracing |

The `.png` files are the product: they are committed, so an app can take its icon and its frames straight from `out/png/`. The pages are for looking at the work and are not committed; the next note, [[run-logogen]], says how to make them.

![Each app unfolding, one row per app: frame 1 on the left, the icon on the right](images/unfolding.png)

## The four apps

| App | Initial | Tile, top left to bottom right |
| --- | --- | --- |
| Simplicial | S | `#f6b08f` to `#dd6a52` (coral) |
| Julix | J | `#c2a8ea` to `#7a5db4` (purple) |
| Articula | A | `#9cc4f2` to `#4570c0` (blue) |
| Malachite | M | `#8fdcbc` to `#2d8a6c` (green) |

The list of apps is the list `DESIGNS` in `src/fold.jl`. Each entry is a name, the two tile colours and the creases; [[add-an-apps-icon]] shows how to add one.

## What is not here

The Paperboat logo is a boat, not a letter, and is made elsewhere. The programs that build pages, fonts or banners from these pictures are not part of logogen either: logogen ends at the PNG files.
