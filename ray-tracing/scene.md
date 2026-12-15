# Scene

`paper` takes the centred corners of the facets and builds what the rays can meet.

## Space

The picture spans −0.5 to 0.5 in x and y. The tile lies in the plane z = 0: a square of half width `TILE_HALF` = 0.46 with corners of radius `TILE_R` = 0.22. A corner $v$ of the sheet goes to

$$X = k (v_x - \tfrac12), \qquad Y = k (v_y - \tfrac12), \qquad Z = k (v_z - z_{\min}) + h$$

with $k$ = `SCALE` = 0.62 and $h$ = `LIFT` = 0.018. The sheet's side is 62 % of the picture and 67 % of the tile. $z_{\min}$ is the lowest corner of this moment, so the paper always hovers just above the tile and never touches it.

Each facet is cut into triangles that share its first corner. The J has 45 triangles, most of them along its rounded corners. Each facet also gets one normal, computed from all its corners and turned toward the camera.

## Camera

The camera looks straight down and has no perspective: all rays are parallel. For pixel $(i, j)$ of a picture of $W$ pixels, the ray starts at

$$x = \frac{i - 1 + \xi_1}{W} - \frac12, \qquad y = \frac12 - \frac{j - 1 + \xi_2}{W}, \qquad z = 5$$

and goes in the direction (0, 0, −1). $\xi_1$ and $\xi_2$ are random numbers between 0 and 1, so the samples of a pixel are spread over its area.

## Intersection

A point of a triangle with corner $a$ and edges $e_1$, $e_2$ is $a + u e_1 + v e_2$ with $u, v \ge 0$ and $u + v \le 1$. The ray $o + \tau d$ meets it where

$$o + \tau d = a + u e_1 + v e_2$$

This is three equations for $\tau$, $u$ and $v$. `hit_tri` solves them with the method of Möller and Trumbore, which uses two cross products and leaves as soon as $u$ or $v$ is out of range:

```.jl
p = cross(d, T.e2); det = dot(T.e1, p)
abs(det) < 1e-12 && return (Inf, 0.0, 0.0)
inv = 1 / det; s = o - T.a
u = dot(s, p) * inv; (u < 0 || u > 1) && return (Inf, 0.0, 0.0)
q = cross(s, T.e1); v = dot(d, q) * inv; (v < 0 || u + v > 1) && return (Inf, 0.0, 0.0)
t = dot(T.e2, q) * inv; t > 1e-7 ? (t, u, v) : (Inf, 0.0, 0.0)
```

`trace` does this for every triangle and keeps the nearest hit. With about fifty triangles no search structure is needed. Only if no triangle is hit does it test the tile, which is one division and a check of the rounded square.

A hit returns the distance, the triangle, and $u$ and $v$. The last two also give the place on the unfolded sheet, because each triangle keeps its three corners from there. The [rolled creases](light.md#rolled-creases) need that place.
