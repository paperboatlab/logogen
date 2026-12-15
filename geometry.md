# Geometry

This stage takes a design and returns its facets: the flat pieces between the creases, still lying on the unfolded sheet. These are the sheet of the J, its two creases, and its three facets.

![The J: sheet, creases, facets](images/geometry.svg)

## Sheet

The sheet is a square of side 1, with (0, 0) at the bottom left and y pointing up. Its corners are rounded with `RADIUS` = 0.2. `rounded_square` makes it a polygon with 44 points, 11 on each corner.

It is one sheet, and no stage cuts it. The letter is made by the creases alone.

## Creases

A crease is `(p, q, α)`: a line from `p` to `q`, and the angle `α` at which it rests. A positive angle lifts the far side of the crease toward the viewer, a negative one drops it. The far side is the one away from the sheet's centre.

`sheet` draws the creases of a design, the lifting ones solid and the dropping ones dashed. The numbers are their places in the design.

```julia
using PaperboatAppLogo
J = appnamed("Julix")
sheet(J)
```

These are the creases of all four designs:

![The creases of the four designs](images/creases.svg)

Most creases run from edge to edge. The A shows the other case: its bar, crease 3, ends exactly on the two legs, and creases 4 and 5 continue it to the edge.

## Facets

`cells` starts with the whole sheet and divides it along one crease after another.

```julia
sheet(J; facets = true)
```

The facets are polygons, kept as lists of corners. This counts the facets of each design:

```julia
[d.name => length(cells(d)) for d in DESIGNS]
```

To divide a polygon, `split` asks for each corner $a$ on which side of the crease it lies. The crease passes through $p$ in the direction $d$:

$$s(a) = d_x (a_y - p_y) - d_y (a_x - p_x)$$

Corners with a positive $s$ go to the left piece, corners with a negative one to the right piece, and corners on the line to both. Where an edge crosses the line, both pieces get the crossing point.

A line has no end but a crease has. `runs_through` therefore checks 99 points along the crease, and only a polygon with one of them inside is divided. This is how the A's bar can stop at the legs.

## Example

A sheet with one crease of your own. Move its two points and run the cell again:

```julia
mine = merge(J, (creases = [((0.3, 0.0), (0.6, 1.0), 26)],))
sheet(mine; facets = true)
```
