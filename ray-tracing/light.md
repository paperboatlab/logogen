# Light

This step takes a point on the paper and returns its brightness. Brightness is one number for all three colour channels, and the tile sends no light back onto the paper. That is why the shadows are grey and never take the tile's colour.

The pictures show the S half open, at `t = 0.5`, as the parts of the light are added one by one. The top row has direct light only, then hard shadows, then soft shadows. The bottom row adds ambient light, then ambient occlusion, then rolled creases.

![The S at t = 0.5, with one more part of the light in each picture](../images/shadows.png)

## Direct light

The light is a ball with centre `LPOS` = (−0.5, 0.95, 0.55) and radius `LRAD` = 0.14. It stands to the upper left and low: seen from the middle of the tile it is 27° above the plane. Light from there rakes over the sheet, so a facet that tilts by 26° changes its brightness a lot.

For a point $x$ with normal $n$ and a point $y$ on the light, let $r = |y - x|$ and $l = (y - x) / r$. The direct light is

$$E = \max(0,\ n \cdot l) \frac{|c|^2}{r^2}$$

where $c$ is the light's centre. The factor $|c|^2 / r^2$ is the fall-off with distance, scaled to 1 at the middle of the picture. The light is close, so this factor changes across one facet. This gives the gradient inside each facet (first picture).

A design can have its own light. The A's is at (−0.15, 1.05, 0.55), near the middle of the top edge, so that both legs get nearly the same light and the A looks symmetric.

## Shadows

A second ray goes from $x$ to $y$. If it meets anything on the way, $E$ is 0. With a single point as the light, shadows have hard edges (second picture).

Instead, every sample takes its own random point $y$ in the ball:

```.jl
function sphere_point(rng, lpos = LPOS, lrad = LRAD)
    while true
        p = Vec(2rand(rng) - 1, 2rand(rng) - 1, 2rand(rng) - 1)
        dot(p, p) <= 1 && return lpos + p * lrad
    end
end
```

It draws points in a cube until one lies in the ball. At the edge of a shadow some of these points are visible and others are not, so the average over the samples goes smoothly from light to dark (third picture). The edge is sharper where the paper that casts the shadow is near, and softer where it is far.

## Ambient light

Where no direct light arrives the paper would be black. A share `AMB` = 0.30 of the light is ambient: it comes from all directions (fourth picture). Alone it is flat, because it is the same everywhere.

## Ambient occlusion

A valley between two facets sees less of its surroundings than an open facet, so it should get less ambient light. Each sample sends one ray in a random direction. If it meets paper or the tile within `REACH` = 0.4, the sample gets no ambient light: $O = 0$, otherwise $O = 1$. Gaps and valleys become dark (fifth picture).

The directions are not uniform. A surface receives light in proportion to the cosine of its angle to the normal, so `cosine_dir` chooses directions with this density. It takes a random point in the unit disc and lifts it to the half sphere above the facet:

$$\omega = \sqrt{\xi_1} \bigl(\cos 2\pi\xi_2\ e_u + \sin 2\pi\xi_2\ e_v\bigr) + \sqrt{1 - \xi_1}\ n$$

where $e_u$, $e_v$ and $n$ are at right angles to each other. With this choice the average of $O$ is already the right one and needs no weights.

## Rolled creases

A crease in paper is not a knife edge. Within `ROLL` = 0.025 of a crease, measured on the unfolded sheet, the normal is blended with that of the facet on the other side (last picture). This is the vertical crease of the J close up, without and with the roll:

![The vertical crease of the J, without and with the roll](../images/roll.png)

At the distance $s$ from the crease the facet's own normal $n$ has the weight

$$w = \tfrac12 + \tfrac12 \sigma\left(\frac{|s|}{\rho}\right), \qquad n' = \frac{w n + (1 - w) n_2}{|w n + (1 - w) n_2|}$$

with $\rho$ = `ROLL`, $\sigma(x) = x^2(3 - 2x)$ as in [Unfolding](../unfolding.md#stages), and $n_2$ the other facet's normal. On the crease both count half, and at the distance $\rho$ only the own normal is left. To find the other facet, the point is mirrored across the crease on the flat sheet, and the facet that contains the mirror image is taken:

```.jl
m = x .- 2s .* [-d[2], d[1]]                                     # mirror across the crease
j = findfirst(P -> inside(P, m), S.cells)
(j === nothing || j == T.cell) && continue
w = 0.5 + 0.5 * smooth(abs(s) / roll)
n = normalize(n * w + S.normals[j] * (1 - w))
```

Only the direct light uses the blended normal. The paper's shape does not change, and the shadow and occlusion rays still see flat facets.

## Sum

The two parts are added and shaped:

$$b = \mathrm{clamp}\bigl((1 - a) \cdot 1.5 E + a O,\ 0,\ 1.2\bigr), \qquad L = 0.95 b^{1.4}$$

with $a$ = `AMB`. The power 1.4 makes dark places darker and leaves bright ones nearly as they are, which gives the facets more contrast. The last step multiplies red, green and blue by 1, 0.99 and 0.97: a very slightly warm white.

```.jl
L = sphere_point(rng, lpos, lrad) - o2; dist = sqrt(dot(L, L)); L = L * (1 / dist)
direct = max(0, dot(n, L)) * dot(lpos, lpos) / dist^2
shadows && direct > 0 && dot(g, L) > 0 && occluded(S, o2, L, dist) && (direct = 0.0)
ao = occluded(S, o2, cosine_dir(g, rng), reach) ? 0.0 : 1.0
val = clamp((1 - amb) * 1.5direct + amb * ao, 0, 1.2)
val = 0.95 * val^1.4                      # more contrast, shade stays grey
c = (val, val, val) .* (1.0, 0.99, 0.97)
```

Here `g` is the triangle's own normal and `n` the blended one. `o2` is the point moved $10^{-5}$ off the paper, so that a ray does not meet the triangle it starts from. `shadows` is on; the figures of these notes turn it off.

This is the finished J with the same six steps. It is open, so shadows and occlusion change little, and the direct light does most of the work.

![The J at rest, with the same six steps](../images/light.png)
