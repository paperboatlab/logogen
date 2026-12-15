# Ray tracing

This stage takes the corners of the folded sheet and returns a picture. It follows rays, straight lines of sight and of light, through a scene with a tile, a sheet of paper above it, and one light.

The preview of `fold.jl` gives each facet one tone:

![The four icons flat-shaded by the preview](../images/flat.svg)

The ray tracer gets the same corners. It adds light that fades across each facet, shadows, dark gaps and soft creases:

![The same four icons ray-traced](../images/icons.png)

`render` makes one picture. `px` is its size in pixels and `spp` the number of samples per pixel:

```julia
using PaperboatAppLogo
J = appnamed("Julix")
picture(render(J, 1.0; px = 192, spp = 16))
```

A sample is one try at the colour of a pixel, with its own random numbers. The pixel is the average of its samples, 96 for the icons.

![The steps for one pixel](../diagrams/pixel.diagram.svg)

[Scene](scene.md) explains the ray and what it meets, [Light](light.md) the light on paper, [Tile](tile.md) the tile's colour, and [Samples](samples.md) the average.

```toctree
[[ray-tracing/scene]]
[[ray-tracing/light]]
[[ray-tracing/tile]]
[[ray-tracing/samples]]
```
