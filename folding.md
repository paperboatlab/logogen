# Folding

This stage takes the facets and an angle for each crease, and returns the corners of every facet in space. The sheet lies in the plane z = 0 and z points toward the viewer. This is the J from the side: flat, then with crease 1 at −26°, then with crease 2 at 26° as well.

![The J from the side, flat and with its creases turned one after the other](images/folding.svg)

## Tree

`tree` decides which facet turns about which crease. It starts at the facet that contains the sheet's centre, `ROOT` = (0.5, 0.5). That facet never turns, so the icon always faces the viewer. From there it goes breadth first to every neighbour: a facet that shares two corners with the current one, both on the same crease.

![The tree of the four designs](images/tree.svg)

The dot marks the centre facet, and each arrow goes from a parent to a child, over the crease the child turns about. Each facet is reached once, and gets one parent and one crease. In the J, both other facets hang on the centre facet. In the S, the top facet hangs on the one below it, so it moves with that one and then turns about its own crease.

## Rotation

Let a child facet share a crease with its parent. The crease passes through $q$ with unit direction $u$, both taken on the flat sheet. Turning by the angle $\beta$ about this line is

$$A(x) = R x + (q - R q), \qquad R = I + \sin\beta K + (1 - \cos\beta) K^2$$

where $K$ is the matrix of the cross product with $u$:

$$K = \begin{bmatrix} 0 & -u_z & u_y \cr u_z & 0 & -u_x \cr -u_y & u_x & 0 \end{bmatrix}$$

The child first makes this turn on the flat sheet and then everything its parent does:

$$T_{\text{child}} = T_{\text{parent}} \circ A, \qquad T_{\text{centre}} = I$$

```.jl
β = ang * cs * (cs == rs ? -1 : 1)                 # away-from-root side lifts toward viewer
A = rot([d; 0], β); q = [p; 0]
T[b] = compose(T[a], (A, q - A * q))
```

`ang` is the crease's angle at this moment, which is `α` at rest. `cs` and `rs` are the sides of the crease on which the child and the sheet's centre lie. They set the sign, so a positive angle lifts the far side whichever way the crease was written down.

At rest every crease keeps its angle: the paper is propped and never pressed flat. With all facets in one plane there would be no edge between light and shade, and no letter.

## Welding

Two facets that meet at a corner each compute where it goes. Along a tree the answers agree, because a turn about a crease leaves the points of the crease where they are. In the S, the J and the M they agree to rounding, about $10^{-16}$.

The A is different. Four facets close a loop around each point where the bar meets a leg, and the tree reaches them by two routes. Creases 4 and 5 are not in the tree at all, since the facets on both sides of them were already reached over the legs. The two routes end in slightly different places, so a tree alone would tear the sheet.

`faces` therefore collects all positions computed for the same point of the flat sheet and uses their average:

```.jl
pos = Dict{Vector{Float64},Vector{Vector{Float64}}}()
for (i, P) in enumerate(C), v in P
    push!(get!(pos, round.(v, digits = 6), []), T[i][1] * [v; 0] + T[i][2])
end
[[sum(pos[round.(v, digits = 6)]) / length(pos[round.(v, digits = 6)]) for v in P] for P in C]
```

The corners stay joined, and the A's facets bend a little instead. At rest no corner of the A moves by more than 3.4 % of the sheet's side, and during the unfolding by no more than 4.3 %.

This also means that the angles written for creases 4 and 5 have no effect. Their angles follow from the legs and the bar.
