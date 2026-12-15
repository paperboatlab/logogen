# Unfolding

This stage gives every crease an angle for every moment `t`, from the folded parcel at `t = 0` to the icon at `t = 1`. It takes the design and the folding of [the last chapter](folding.md), and adds a plan: the side to which each crease folds and the order in which the creases open.

![The J unfolding in nine frames, from t = 0 to t = 1](images/julix-unfolding.png)

## Angles

Crease $k$ goes from its parcel angle to its rest angle $\alpha_k$:

$$\theta_k(t) = \alpha_k + (s_k D - \alpha_k) \bigl(1 - p_k(t)\bigr)$$

- $D$ is the parcel's fold angle, `FOLDED` = 150°. A design can set its own with `folded`; the A uses 178°.
- $s_k$ is the fold side. With $s_k = 1$ the paper is folded toward the viewer and opens from the front, with $s_k = -1$ it is folded behind. A value in between is a shallower fold.
- $p_k$ is the crease's progress, from 0 to 1.

## Stages

The creases open in stages of one or two, so at most two move at once. With $S$ stages of equal length, a crease of stage $i$ has the progress

$$p(t) = \sigma\bigl(\mathrm{clamp}(S t - (i - 1),\ 0,\ 1)\bigr), \qquad \sigma(x) = x^2 (3 - 2x)$$

$\sigma$ has zero slope at both ends, so every stage starts and stops gently. A design with two creases always opens them one at a time.

```.jl
prog(k) = smooth(clamp(S * t - (findfirst(g -> k in g, order) - 1), 0, 1))
deep = hasproperty(design, :folded) ? design.folded : FOLDED
```

## Overlaps

Paper must not pass through paper at any moment. `overlaps` tests this for one moment: it cuts every facet into triangles and asks, for each pair of facets, whether an edge of one triangle pierces a triangle of the other. Facets that share an edge are skipped, because they touch by construction. The result is the number of facets that pass through a later one in the list.

Whether paper meets paper depends on the fold sides. Here is the S at `t = 0.2`: on the left with all three creases folded to the front, where two facets pass through each other, on the right with the sides of its plan.

![The S at t = 0.2 with all creases to the front, and with its plan](images/sides.png)

## Search

`plan` tries every combination of fold sides with every order of stages. The number of candidates grows fast with the creases: 2 for the J, 96 for the S, 384 for the A and 1056 for the M. Each candidate is simulated at 20 moments, $t = 0, 0.05, \dots, 0.95$, and gets the cost

$$c = n_{\text{overlap}} + 0.1 n_0 + 0.01 n_- + 0.001 S$$

```.jl
bad(p) = sum(overlaps(design, t, p) for t in 0:0.05:0.95)
s, o = argmin(cands) do (s, o)
    bad((s, o)) + 0.1count(==(0), s) + 0.01count(==(-1), s) + 0.001length(o)
end
```

$n_{\text{overlap}}$ is the sum of the overlaps, $n_0$ the number of creases that start flat, $n_-$ the number folded behind and $S$ the number of stages. The weights are far enough apart to act as an order: first no overlap, then no crease that starts flat, then folds to the front, then few stages. The plans it finds:

| Icon | Fold sides | Stages |
| --- | --- | --- |
| S | front, behind, front | 2, then 1 and 3 |
| J | front, behind | 1, then 2 |
| A | behind, front, front, front, front | 3, then 2, then 1 |
| M | behind, front, behind, front | 2 and 3, then 1 and 4 |

The A's creases 4 and 5 are not in its stages because nothing turns about them ([Folding](folding.md)).

A crease may start flat ($s_k = 0$) only if it crosses another one in the middle of the sheet, since paper cannot hold two crossing creases deeply folded at once. None of the four designs has such a crossing.

A design can fix a part of the plan. `front` lists creases that must fold to the front, and `steps` gives the stages. The J uses both, so that its right part opens first, from the front.

## Fallback

For the A none of the 384 candidates is clean; the best still counts 2 overlaps. Then `plan` takes that best candidate and folds one crease less deep, starting with the crease that opens first, in steps of 1/15 of the parcel angle, until no overlap is left:

```.jl
for k in reduce(vcat, o), m in 1-1/15:-1/15:1/15
    s2 = copy(s); s2[k] = sign(s[k]) * m
    bad((s2, o)) == 0 && (s = s2; @goto clean)
end
```

For the A the first step is enough: its bar folds to 14/15 of 178°, which is 166°. At the end every crease that is not fully folded is pushed as deep as it goes without overlap, in the same steps.

If no single crease is enough, the plan keeps its overlaps. The program does not stop, but the tests fail ([Usage](usage.md)).

## Centring

The folded paper lies to one side of the centre facet, so it would sit off-centre in the tile. `centring` measures this at 201 moments, as the distance from the tile's middle to the middle of the paper's bounding box:

$$r(t) = \tfrac12 - \tfrac12\bigl(\max(t) + \min(t)\bigr)$$

$\max(t)$ and $\min(t)$ are the largest and smallest coordinate of any corner. `centring` does this in x and in y and keeps only the axis with the larger offset, so the paper moves along one line. The offset is smoothed with a Gaussian of width 0.08 in `t`, and a straight ramp is taken off so that it ends at exactly zero:

$$\delta(t) = g(t) - t g(1), \qquad g = \text{smoothed } r$$

The J's parcel where the folding leaves it, the same parcel centred, and the icon:

![The J's parcel before and after centring, and the icon](images/centring.svg)

`cfaces` adds $\delta(t)$ to the corners that `faces` returns. It moves the J's parcel 0.19 sheet sides to the right, the S's 0.14 up and the A's 0.20 down. The M is symmetric and does not move. At `t = 1` the icon lies exactly where its creases were designed.
