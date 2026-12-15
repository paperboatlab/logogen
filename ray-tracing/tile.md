# Tile

This step takes a point on the tile and returns its colour. The tile is flat: it has a gradient and the paper's shadow, and the light does not fall on it. It stays one calm surface in the app's colour, and only the paper is shaded.

## Gradient

The gradient runs from the top left corner to the bottom right one. A point $(x, y)$ has the position

$$w = \mathrm{clamp}\left(\frac{x - y}{4 \cdot 0.46} + \frac12,\ 0,\ 1\right)$$

between the design's two colours. They are mixed as they are written, in sRGB, and the mix is then converted to linear light, where all the sums of the ray tracer are made:

```.jl
function tile_color(bg, x, y)                               # diagonal gradient, linear light
    w = clamp((x - y) / (4TILE_HALF) + 0.5, 0, 1)            # top-left → bottom-right
    a, b = hexrgb(bg[1]) ./ 255, hexrgb(bg[2]) ./ 255
    srgb2lin.(a .+ (b .- a) .* w)
end
```

## Shadow

The paper's shadow on the tile is not traced. `drop_shadow` computes it from the distance $d$ to the paper's outline as seen from above:

$$h = \Bigl(1 - \sigma\bigl(\min(d / 0.04,\ 1)\bigr)\Bigr)^{1.5}, \qquad C = C_{\text{gradient}} (1 - 0.22 h)$$

At the paper's edge the tile loses 22 % of its light (`DARK`), and at a distance of 0.04 (`BLUR`), which is 31 px in a 768 px icon, nothing. The shadow has the same width on all sides, because `DROP`, the offset downward, is 0. It makes the paper stand off the tile without pointing to a light.
