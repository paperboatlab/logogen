# Geometry

This stage takes a design and returns its facets: the flat pieces between the creases, still lying on the unfolded sheet. These are the three steps for the J: the sheet, its two creases, its three facets.

![The J: sheet, creases, facets](images/geometry.svg)

## Sheet

The sheet is the unit square, with (0, 0) at the bottom left and y pointing up. Its corners are rounded with `RADIUS` = 0.2. `rounded_square` makes it a polygon: each corner is an arc of ten steps, so the sheet has 44 points.

It is one sheet, and no stage cuts it. The letter is made by the creases alone, so facets that share an edge here still share it after the folding.

## Creases

A crease is `(p, q, α)`: a segment from `p` to `q`, and the angle `α` at which it rests. A positive angle lifts the far side of the crease toward the viewer, a negative one drops it. The far side is the one away from the sheet's centre.

In these drawings of the four designs the lifting creases are solid and the dropping ones dashed. The numbers are the creases' places in the design.

![The creases of the four designs](images/creases.svg)

Most creases run from edge to edge of the sheet. The A shows the other case: its bar, crease 3, ends exactly on the two legs, and creases 4 and 5 continue it to the edge, mirrored across each leg.

## Facets

`cells` starts with the whole sheet and divides it along one crease after another. The pieces are polygons that still share their edges, so this is no cut in the paper.

```.jl
function cells(design)
    C = [rounded_square()]
    for (p, q, _) in design.creases
        p, q = collect(p), collect(q)
        C = reduce(vcat, [runs_through(P, p, q) ? filter(P -> length(P) >= 3, collect(split(P, p, q - p))) : [P] for P in C])
    end
    C
end
```

`split` cuts a polygon `P` by the line through $p$ with direction $d$. The sign of a cross product says on which side a point $a$ lies:

$$s(a) = d \times (a - p) = d_x (a_y - p_y) - d_y (a_x - p_x)$$

Points with $s \ge 0$ go to the left piece and points with $s \le 0$ to the right one. Where an edge from $a$ to $b$ changes sign, both pieces get the crossing point

$$x = a + \frac{s(a)}{s(a) - s(b)} (b - a)$$

A point closer to the line than $10^{-9}$ counts as on it and goes to both pieces without a new point. A convex polygon cut by a line gives two convex polygons, so every facet stays convex.

A line is infinite but a crease is not. `runs_through` therefore tests 99 points along the crease, and `split` is called only for the polygons that have one of them strictly inside. This is how the A's bar can stop at the legs.

The result is 4 facets for the S, 3 for the J, 6 for the A and 5 for the M.
