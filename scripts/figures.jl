# Every picture in the notes, made again by the code they describe. Nothing is drawn by hand.
# Run (from the repository's root): julia -t auto scripts/figures.jl → images/   (needs `magick`)
# icons.png, unfolding.png and sizes.png are the pictures of out/png put side by side, so render those first
# (src/render.jl) when a design or a setting has changed.
include(joinpath(@__DIR__, "..", "src", "render.jl"))

const IMAGES = normpath(joinpath(@__DIR__, "..", "images"))
const J = appnamed("Julix")
const V = (name = "V", bg = ("#e9c46a", "#b5832a"), creases = [
    ((0.12, 1.0), (0.5, 0.0), 34),
    ((0.5, 0.0), (0.88, 1.0), 34)])

# ── drawings: the same tile and the same scale as `svg` in fold.jl ──
const SIDE = 260
at(v; size = SIDE) = (size / 2 + 0.62size * (v[1] - 0.5), size / 2 - 0.62size * (v[2] - 0.5))
xy(v) = join(round.(at(v), digits = 2), ",")
centre(P) = (w = [cr(P[i], P[mod1(i + 1, end)]) for i in eachindex(P)];              # a polygon's centre of area
    sum(w[i] * (P[i] + P[mod1(i + 1, end)]) for i in eachindex(P)) / 3sum(w))
label(v, s) = ((x, y) = at(v); "<circle cx='$x' cy='$y' r='9' fill='#fff' stroke='#555' stroke-width='0.8'/>" *
    "<text x='$x' y='$(y + 4)' text-anchor='middle' font-family='system-ui,sans-serif' font-size='11' fill='#333'>$s</text>")

"""The flat sheet on its tile: the outline, the creases with their numbers (lifting ones solid, dropping ones dashed), the
facets in two greys and the tree from the centre facet, each where asked."""
function sheet(d; creases = false, facets = false, tree = false, id)
    io = IOBuffer(); s = SIDE
    print(io, """<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 $s $s' width='$s' height='$s'>
    <defs><linearGradient id='b$id' x1='0' y1='0' x2='1' y2='1'><stop offset='0' stop-color='$(d.bg[1])'/><stop offset='1' stop-color='$(d.bg[2])'/></linearGradient>
    <marker id='a$id' viewBox='0 0 10 10' refX='9' refY='5' markerWidth='7' markerHeight='7' orient='auto'><path d='M0 1 9 5 0 9z' fill='#333'/></marker></defs>
    <rect x='$(s * .04)' y='$(s * .04)' width='$(s * .92)' height='$(s * .92)' rx='$(s * .22)' fill='url(#b$id)'/>
    """)
    C, _, root, edges, _ = Main.tree(d)
    for (i, P) in enumerate(facets ? C : [rounded_square()])
        fill = !facets || i == root ? "#ffffff" : rgbs(PAPER .- 14 * mod(i, 3))
        print(io, "<polygon points='", join(xy.(P), " "), "' fill='$fill' stroke='#8a8a8a' stroke-width='$(facets ? 1 : 0.6)'/>\n")
    end
    if creases
        for (k, (p, q, α)) in enumerate(d.creases)
            (x1, y1), (x2, y2) = at(p), at(q)
            print(io, "<line x1='$x1' y1='$y1' x2='$x2' y2='$y2' stroke='$(d.bg[2])' stroke-width='2.4'$(α < 0 ? " stroke-dasharray='7 4'" : "")/>\n")
        end
        foreach(k -> print(io, label((collect(d.creases[k][1]) + collect(d.creases[k][2])) / 2, k)), eachindex(d.creases))
    end
    if tree
        c = centre.(C)
        for (a, b, k) in edges
            (x1, y1), (x2, y2) = at(c[a]), at(c[b])
            print(io, "<line x1='$x1' y1='$y1' x2='$x2' y2='$y2' stroke='#333' stroke-width='1.6' marker-end='url(#a$id)'/>\n")
        end
        (x, y) = at(c[root]); print(io, "<circle cx='$x' cy='$y' r='5' fill='#333'/>\n")
    end
    print(io, "</svg>"); String(take!(io))
end

"""SVG pictures side by side, in rows of `n`, in one file."""
function row(file, pictures; n = length(pictures), gap = 12)
    rows = cld(length(pictures), n); w, h = n * SIDE + (n - 1) * gap, rows * SIDE + (rows - 1) * gap
    io = IOBuffer(); print(io, "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 $w $h' width='$w' height='$h'>\n")
    for (i, p) in enumerate(pictures)
        x, y = mod(i - 1, n) * (SIDE + gap), div(i - 1, n) * (SIDE + gap)
        println(io, replace(p, "<svg " => "<svg x='$x' y='$y' "; count = 1))
    end
    println(io, "</svg>"); write(joinpath(IMAGES, file), String(take!(io))); println("wrote images/", file)
end
flat(F, d; id, o...) = svg(F, d.bg; size = SIDE, id, o...)
tilted(F, d; id) = flat(F, d; id, yaw = -32, pitch = 28)      # the preview's three-quarter view

# ── rendered pictures side by side ──
joined(file, args...) = (run(`magick $(reduce(vcat, args)) -strip $(joinpath(IMAGES, file))`); println("wrote images/", file))
function rendered(f, n)                                            # n pictures made by f(k, path) in a temporary folder
    dir = mktempdir(); paths = [joinpath(dir, "$k.png") for k in 1:n]
    foreach(k -> f(k, paths[k]), 1:n); paths
end
apart(gap) = ["-background", "none", "-gravity", "center", "-bordercolor", "none", "-border", "$(gap)x$gap"]

function drawings()
    row("geometry.svg", [sheet(J; id = "a"), sheet(J; creases = true, id = "b"), sheet(J; facets = true, id = "c")])
    row("creases.svg", [sheet(d; creases = true, id = "d$i") for (i, d) in enumerate(DESIGNS)])
    row("tree.svg", [sheet(d; facets = true, tree = true, id = "t$i") for (i, d) in enumerate(DESIGNS)])
    bent(a, b) = merge(J, (creases = [(J.creases[1][1:2]..., a), (J.creases[2][1:2]..., b)],))     # J, at other angles
    at_rest(d) = faces(d, 1.0; p = ([1.0, 1.0], [[1], [2]]))
    row("folding.svg", [tilted(at_rest(bent(a, b)), J; id = "f$i") for (i, (a, b)) in enumerate([(0, 0), (-26, 0), (-26, 26)])])
    row("flat.svg", [flat(cfaces(d, 1.0), d; id = "l$i") for (i, d) in enumerate(DESIGNS)])
    row("centring.svg", [flat(F, J; id = "c$i") for (i, F) in enumerate([faces(J, 0.0), cfaces(J, 0.0), cfaces(J, 1.0)])])
end

const PX, SPP = 384, 96
off = (amb = 0.0, reach = 0.0, roll = 0.0, shadows = false)          # every part of the light off but the direct one
function light()
    steps = [merge(off, (lrad = 0.0,)), merge(off, (lrad = 0.0, shadows = true)), merge(off, (shadows = true,)),
             merge(off, (shadows = true, amb = AMB)), merge(off, (shadows = true, amb = AMB, reach = REACH)), (;)]
    S = appnamed("Simplicial")
    for (file, d, t) in (("light.png", J, 1.0), ("shadows.png", S, 0.5))
        p = rendered((k, path) -> save(render(d, t; px = PX, spp = SPP, steps[k]...), path; grain = 0), length(steps))
        joined(file, "(", p[1:3], "+append", ")", "(", p[4:6], "+append", ")", "-append")
    end
    every = merge(S, (name = "every crease to the front",)); PLANS[every.name] = ([1.0, 1.0, 1.0], plan(S)[2])
    p = rendered((k, path) -> save(render((every, S)[k], 0.2; px = PX, spp = SPP), path), 2)
    joined("sides.png", p, "+append")
    p = rendered((k, path) -> save(render(J, 1.0; px = 1024, spp = 64, roll = (0.0, ROLL)[k]), path; grain = 0), 2)
    joined("roll.png", p, "-crop", "384x384+480+320", "+repage", apart(4), "+append")
end
function output()
    p = rendered((k, path) -> save(render(J, 1.0; px = 128, spp = (1, 4, 16, 96)[k]), path; grain = 0), 4)
    joined("samples.png", p, "-filter", "point", "-resize", "256x256", "+append")
    img = render(J, 1.0; px = 512, spp = SPP)
    p = rendered((k, path) -> save(img, path; grain = (0.0, GRAIN)[k]), 2)
    joined("grain.png", p, "-crop", "192x192+226+160", "+repage", "-filter", "point", "-resize", "384x384", apart(4), "+append")
end

png(name) = joinpath(PNG, lowercase(name) * ".png")
function sets()                                                     # from out/png: every app together
    joined("icons.png", [png(d.name) for d in DESIGNS], "-resize", "256x256", "+append")
    strip(files) = ["(", files..., "+append", ")"]
    joined("unfolding.png", reduce(vcat, [strip([png("$(d.name)-0$k") for k in 1:9]) for d in DESIGNS]), "-append", "-resize", "1152x")
    joined("julix-unfolding.png", [png("julix-0$k") for k in 1:9], "-resize", "128x128", "+append")
    sizes = reduce(vcat, [["(", png("Julix"), "-resize", "$(s)x$s", ")"] for s in (256, 128, 64, 32, 16)])
    band(colour) = ["(", sizes..., "-background", colour, "-gravity", "center", "-bordercolor", colour, "-border", "12x12", "-alpha", "remove", "+append", ")"]
    joined("sizes.png", band("#f1f0ed"), band("#1c1c1e"), "+append")
end
function example()                                                  # the V of the last chapter
    row("v.svg", [sheet(V; creases = true, id = "v1"), sheet(V; facets = true, tree = true, id = "v2"), flat(cfaces(V, 1.0), V; id = "v3")])
    save(render(V, 1.0; px = 512, spp = SPP), joinpath(IMAGES, "v.png")); println("wrote images/v.png")
    p = rendered((k, path) -> save(render(V, (k - 1) / 8; px = 384, spp = 32), path), 9)
    joined("v-unfolding.png", p, "-resize", "128x128", "+append")
end

if abspath(PROGRAM_FILE) == @__FILE__
    mkpath(IMAGES)
    drawings(); light(); output(); sets(); example()
end
