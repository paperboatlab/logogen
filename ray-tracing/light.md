# Light

This step takes a point on the paper and returns its brightness. It is one number for all colours, so the shadows on the paper are grey and never take the tile's colour.

The example is the S while it unfolds, because its flaps throw shadows. The first cell searches the plan of the S, which takes a few seconds, once per session.

```julia
using PaperboatAppLogo
S = appnamed("Simplicial")
picture(render(S, 0.7; px = 192, spp = 16); grain = 0)
```

These are the parts of the light added one by one, on the S at `t = 0.5`. Top row: direct light, hard shadows, soft shadows. Bottom row: ambient light, ambient occlusion, rolled creases.

![The S at t = 0.5, with one more part of the light in each picture](../images/shadows.png)

## Direct light

The light is a ball with its centre at `LPOS` = (−0.5, 0.95, 0.55) and the radius `LRAD` = 0.14. It stands low at the upper left, so a small tilt of a facet changes its brightness a lot.

$$E = \max(0,\ n \cdot l) \frac{|c|^2}{r^2}$$

$n$ is the normal of the facet and $l$ the direction to the light: a facet that faces the light is bright, one that faces away is dark. $r$ is the distance to the light, and $|c|$ the distance from the light's centre to the middle of the tile. The light is near, so its strength changes across one facet, and each facet gets a soft gradient.

A design can have its own light. The A's stands near the middle of the top edge, so that both legs are lit alike.

## Shadows

A second ray goes from the paper to the light. If it meets anything on the way, there is no direct light.

If all rays go to one point, shadows have hard edges. Instead, each sample goes to its own random point in the ball:

```julia
using Random
rng = Xoshiro(1)      # random numbers that start at the same place each time
[sphere_point(rng) for _ in 1:4]
```

At the edge of a shadow, some of these points are hidden and others are not, and the average gives a soft edge. On the left the ball has no size, on the right it has:

```julia
hard = render(S, 0.7; px = 192, spp = 16, lrad = 0)
soft = render(S, 0.7; px = 192, spp = 16)
picture([hard soft]; grain = 0)
```

## Ambient light

Without other light, a shadow would be black. A share `AMB` = 0.30 of the light is ambient: it comes from all directions. Here it is 0 on the left and 0.30 on the right:

```julia
dark = render(S, 0.7; px = 192, spp = 16, amb = 0)
picture([dark soft]; grain = 0)
```

## Ambient occlusion

A valley in the paper sees less of its surroundings, so it should get less ambient light. Each sample sends one ray in a random direction. If it meets something within `REACH` = 0.4, the sample gets no ambient light. On the left this is off:

```julia
bright = render(S, 0.7; px = 192, spp = 16, reach = 0)
picture([bright soft]; grain = 0)
```

`cosine_dir` chooses the direction. Directions near the normal are more likely, because light from there counts more.

## Rolled creases

A crease in paper is not as sharp as a knife. Within `ROLL` = 0.025 of a crease, the normal is blended with the one of the facet on the other side. This is the vertical crease of the J close up, without and with the roll:

![The vertical crease of the J, without and with the roll](../images/roll.png)

On the crease both normals count half. Away from it, the facet's own normal $n$ gets the weight

$$w = \tfrac12 + \tfrac12 \sigma(s / \rho)$$

where $s$ is the distance from the crease, $\rho$ is `ROLL`, and $\sigma$ is the gentle curve from [Unfolding](../unfolding.md#stages). Four times the roll makes the paper look thick and soft:

```julia
J = appnamed("Julix")
sharp = render(J, 1.0; px = 192, spp = 16, roll = 0)
thick = render(J, 1.0; px = 192, spp = 16, roll = 0.1)
picture([sharp thick]; grain = 0)
```

Only the direct light uses the blended normal. The shape of the paper does not change.

## Sum

The direct light $E$ and the ambient light $O$, which is 0 or 1, are added with the ambient share $a$ = `AMB`:

$$b = (1 - a) \cdot 1.5 E + a O, \qquad L = 0.95 b^{1.4}$$

$b$ is cut to the range 0 to 1.2. The power 1.4 makes dark places darker, which gives the facets more contrast. At the end the colour is made very slightly warm: green gets 99 % of $L$ and blue 97 %.

This is the J at rest with the same six parts. It is open, so the direct light does most of the work.

![The J at rest, with the same six steps](../images/light.png)
