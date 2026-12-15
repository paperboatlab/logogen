# Ray tracing

This stage takes the corners of the folded sheet and returns a picture in linear light. It follows rays through a scene made for this one purpose: a tile, a sheet of paper above it, one light.

The preview of `fold.jl` gives each facet one tone:

![The four icons flat-shaded by the preview](../images/flat.svg)

The ray tracer gets the same corners:

![The same four icons ray-traced](../images/icons.png)

It lets the light fall off inside each facet, adds shadows, darkens the places that light cannot reach, and softens the creases.

For each pixel, `render` repeats the same steps 96 times, each time with new random numbers, and takes the average:

1. Choose a point in the pixel and send a ray straight down ([Scene](scene.md)).
2. If it meets paper, compute the light there with one ray to the light and one in a random direction ([Light](light.md)).
3. If it meets the tile, take the gradient's colour and the paper's shadow ([Tile](tile.md)).
4. If it meets nothing, the sample counts as transparent ([Samples](samples.md)).

```toctree
[[ray-tracing/scene]]
[[ray-tracing/light]]
[[ray-tracing/tile]]
[[ray-tracing/samples]]
```
