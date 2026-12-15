---
title: Ray tracing
---

# Ray tracing

`src/render.jl` turns the folded facets of [[how-an-icon-folds]] into a picture. It is a small ray tracer written for this one scene: a tile, a sheet of paper lying on it, one light. It draws in linear light, adds film grain at the end, and writes a PNG through ImageMagick.

## The scene

The picture spans −0.5 to 0.5 in x and y. The tile lies on the plane z = 0, a rounded square (`TILE_HALF` 0.46, corner radius `TILE_R` 0.22). The camera looks straight down −z with no perspective, so every pixel sends one ray straight down from above the tile. The paper (`SCALE` 0.62 of the picture, about 62 % of the tile) hovers `LIFT` = 0.018 above the tile and is cut into triangles, which the rays test one by one. Where a ray meets paper and tile, the paper is always in front.

## The light

One light, a small ball: centre `LPOS` = (−0.5, 0.95, 0.55), radius `LRAD` = 0.14. It stands low and to the upper left, so the facets that tilt toward it are bright and the ones that tilt away are dark; that contrast is what makes the initial readable. A design can set its own `light` instead (the A's light is at the top of the picture, near the middle, so the A stays symmetrical).

Every sample picks a random point inside the ball and asks whether the paper at that spot can see it. Points that cannot are in shadow, so the shadows have soft edges, and a facet's brightness falls off with its distance from the light. Averaged over many samples this is a soft sphere light, not a point light.

## The paper

The paper is a matte, neutral grey-white: it only scatters light, it has no gloss. Each sample works out three things.

- **Direct light.** How squarely the facet faces the light (the cosine of the angle), scaled by distance, and zero if something blocks the ray to the light.
- **Ambient occlusion.** `AMB` = 0.30 of the light is ambient. One ray leaves the surface in a random direction, favouring directions near the surface's normal, and if it hits paper within 0.4 the ambient part is lost there. Valleys and the gaps under raised folds go dark, which is what gives the folds depth.
- **Rolled creases.** A crease is not a knife edge. Within `ROLL` = 0.025 of a crease the surface normal is blended with the neighbouring facet's, half and half on the line itself, so the light rolls softly across the fold.

The two parts are added (0.7 of the direct light, boosted by 1.5, plus 0.3 of the ambient part), raised to the power 1.4 for contrast, scaled by 0.95 and multiplied by a very slight warm tint.

## The tile

The tile is a diagonal gradient between the app's two colours, from top left to bottom right, computed in linear light. The light does not fall off across it, so the tile reads as a flat coloured surface. The paper casts a soft shadow onto it: full under the paper, fading over `BLUR` = 0.04 outside the paper's outline, `DARK` = 0.22 deep, with no offset (`DROP` = 0), so the shadow is even all round.

## Samples and noise

Each pixel takes `spp` samples (96 by default), each at a random point inside the pixel. The share of samples that hit anything becomes the pixel's alpha, which is the anti-aliasing at the tile's edge. The random choices (the point in the pixel, the point on the light, the occlusion direction) make the image noisy, and the noise falls with the square root of `spp`: four times the samples halves it. Every image row has its own random sequence, seeded by the row number, so a picture is the same on every run and on every number of threads. The unfolding frames are half the icon's size and use a third of the samples, never fewer than 16.

After the tone step comes film grain: random noise of standard deviation `GRAIN` = 0.035 added in display colour, and only where there is paper (weighted by how much of the pixel is paper). The tile stays clean. The grain is the same on every run too, from its own seed.

## Settings to change

The constants are at the top of `src/render.jl`; edit one and render again.

| Setting | Default | Effect |
| --- | --- | --- |
| `SCALE` | 0.62 | the paper's size relative to the picture |
| `TILE_HALF`, `TILE_R` | 0.46, 0.22 | the tile's half width and corner radius |
| `LPOS`, `LRAD` | (−0.5, 0.95, 0.55), 0.14 | where the light is and how big: a larger ball, softer shadows |
| `light` (in a design) | not set | this icon's own light position |
| `AMB` | 0.30 | the ambient share: higher is flatter, lower is more contrast |
| `ROLL` | 0.025 | how wide a crease rolls: higher is softer |
| `BLUR`, `DROP`, `DARK` | 0.04, 0, 0.22 | the paper's shadow on the tile: softness, offset, depth |
| `LIFT` | 0.018 | how far the paper hovers above the tile |
| `GRAIN` | 0.035 | the film grain; 0 turns it off |

From the command line, `px` and `spp` ([[run-logogen]]) set the size and the noise: `julia -t auto src/render.jl Julix 256 16 9` is a quick, noisy look, and 1024 and 256 a slow, clean one.
