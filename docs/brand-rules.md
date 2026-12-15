---
title: Brand rules
---

# Brand rules

How the icons look is settled by a short list of rules. logogen follows them, and an icon added later follows them too. They are written here as the program applies them; where a rule is a number, the note says where it is set.

## The tile

- Every icon is a rounded square filled with a soft two-tone diagonal gradient in the app's own colour: lighter at the top left, deeper at the bottom right.
- Each app has one colour and no other app shares it (the four are in [[what-logogen-makes]]). Apart from its colour and its initial, no icon differs in style from another.
- The tile is flat: the light does not fall off across it. The only thing that darkens it is the paper's soft shadow.

## The paper

- One white sheet of paper, about 62 % of the tile (`SCALE` in `src/render.jl`). It is never cut: the initial is made by creases alone.
- Nothing is a flat fill. The shading comes from light falling off inside each facet, with deep neutral-grey shadows, strong contrast between facets, and a little film grain on the paper (and only on it). The shadows stay grey, not tinted by the tile.
- A crease is a chord across the sheet, or ends on another crease. Creases may cross.
- At rest the paper is propped, not pressed flat: every crease keeps its own angle, so the folds stand a little and cast soft shadows.

## The light

- The shared light stands low and to the upper left. It rakes across the facets, so each panel has its own brightness and the initial shows in light and shadow.
- A design may keep its own light when the shared one would spoil it. The A's light is moved to the top, so the A is symmetrical and its legs fold deeper to keep their contrast.

## Unfolding

The icon is also an animation: it starts as a folded parcel and opens to the icon. The rules for the opening hold for every icon.

- The centre facet stays put and faces the screen the whole time.
- The creases unfold from the front where they can, and from the back where a front fold would make layers overlap.
- At most two creases move at once. An icon with only two creases opens them one at a time.
- Paper never passes through paper, at any moment.
- Every crease folds once. A crease that cannot fold fully without overlap, such as a bar crossing two legs, folds as far as it can.
- The folded piece stays centred in the tile while it opens, moving along one axis only and easing to rest, so the finished icon sits exactly where it was designed.
- Nine frames per icon are kept, from the parcel to the finished icon.

`plan` in `src/fold.jl` chooses the fold sides and the order by simulation, so a new design gets these rules without hand-tuning ([[how-an-icon-folds]]).

## One set

- Every icon in `out/png/` is rendered by the same version of the program with the same settings ([[ray-tracing]]), so the set looks like one family. When a setting changes, render all of them again.
- The pictures are committed, and the same command gives the same pixels on the same version of Julia ([[run-logogen]]).

## What is out of scope

The Paperboat logo, the boat, follows its own rules and is made elsewhere. Text, fonts and interface drawing are not logogen's: it makes the app icons and their unfolding frames, and stops at the PNG files.
