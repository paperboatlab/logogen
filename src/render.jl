# The ray tracer: the folded sheet as a picture. A paper-art look: light falls off inside each
# facet (a near, soft sphere light), creases roll softly and darken with ambient
# occlusion, neutral greys, film grain. The tile keeps its gradient: no light falloff on it,
# only a soft drop shadow around the paper. Grain is on the paper only.
# Run (from the repository's root): julia -t auto src/render.jl [Name] [px] [spp] [frames]   one app → out/<name>.html
#                     (Name: Simplicial, Julix, Articula or Malachite: the names in DESIGNS, fold.jl)
#                     julia -t auto src/render.jl all [px] [spp] [frames]      every app → out/review.html
# PNGs (final icon + unfolding frames) go to out/png/.
#   → <name>.png (final), <name>-NN.png (unfolding frames at px/2), <name>.html   (needs `magick`)
module Render
include("fold.jl")                   # the letters: designs, folding, centring
using .Fold: DESIGNS, OUT, PNG, cells, cfaces, cr, hexrgb, inside, smooth
using LinearAlgebra, Random, Base64

struct Vec; x::Float64; y::Float64; z::Float64; end
Base.:+(a::Vec, b::Vec) = Vec(a.x + b.x, a.y + b.y, a.z + b.z)
Base.:-(a::Vec, b::Vec) = Vec(a.x - b.x, a.y - b.y, a.z - b.z)
Base.:*(a::Vec, s::Real) = Vec(a.x * s, a.y * s, a.z * s)
Base.:*(s::Real, a::Vec) = a * s
LinearAlgebra.dot(a::Vec, b::Vec) = a.x * b.x + a.y * b.y + a.z * b.z
LinearAlgebra.cross(a::Vec, b::Vec) = Vec(a.y * b.z - a.z * b.y, a.z * b.x - a.x * b.z, a.x * b.y - a.y * b.x)
LinearAlgebra.normalize(a::Vec) = a * (1 / sqrt(dot(a, a)))
Base.show(io::IO, a::Vec) = print(io, "Vec(", join(round.((a.x, a.y, a.z); digits = 3), ", "), ")")

# ── scene (world: image spans [-0.5, 0.5]², tile on z = 0, camera looks down -z) ──
const SCALE = 0.62                    # paper size relative to the image
const TILE_HALF, TILE_R = 0.46, 0.22
const LPOS, LRAD = Vec(-0.5, 0.95, 0.55), 0.14    # near sphere light, low from the upper left
const AMB = 0.30                      # ambient share on the paper
const REACH = 0.4                     # how far ambient occlusion looks for something in the way
const ROLL = 0.025                    # crease roll radius, in sheet units
const BLUR, DROP, DARK = 0.04, 0.0, 0.22     # paper's shadow on the tile: softness, offset down (none: even all round), depth
const LIFT = 0.018                   # paper hovers this far above the tile
const GRAIN = 0.035                   # film grain σ (display space)

struct Tri; a::Vec; e1::Vec; e2::Vec; n::Vec; cell::Int; r::NTuple{3,Vector{Float64}}; end
struct Paper; tris::Vector{Tri}; cells::Vector; normals::Vector{Vec}; lines::Vector; outline::Vector; end

const APPS = DESIGNS
seg(p, q) = (p, normalize(q - p), norm(q - p))     # a crease: its point, direction and length
appnamed(name) = APPS[findfirst(d -> d.name == name, APPS)]


function paper(design, t)
    F = cfaces(design, t)
    C = cells(design)
    zmin = minimum(v[3] for f in F for v in f)
    P(v) = Vec((v[1] - 0.5) * SCALE, (v[2] - 0.5) * SCALE, (v[3] - zmin) * SCALE + LIFT)  # floats just above the tile
    tris, normals = Tri[], Vec[]
    for (ci, f) in enumerate(F)
        n = Vec(sum(cross(f[j], f[mod1(j + 1, end)]) for j in eachindex(f))...)
        n = normalize(n.z < 0 ? n * -1 : n)                   # the side facing the camera
        push!(normals, n)
        for i in 2:length(f)-1
            a, b, c = P(f[1]), P(f[i]), P(f[i+1])
            g = cross(b - a, c - a); dot(g, g) < 1e-14 && continue
            push!(tris, Tri(a, b - a, c - a, normalize(g), ci, (C[ci][1], C[ci][i], C[ci][i+1])))
        end
    end
    lines = [seg(collect(p), collect(q)) for (p, q, _) in design.creases]
    outline = [[(P(v).x, P(v).y) for v in f] for f in F]     # paper seen from the camera
    Paper(tris, C, normals, lines, outline)
end

function hit_tri(T::Tri, o::Vec, d::Vec)        # Möller–Trumbore → (t, u, v)
    p = cross(d, T.e2); det = dot(T.e1, p)
    abs(det) < 1e-12 && return (Inf, 0.0, 0.0)
    inv = 1 / det; s = o - T.a
    u = dot(s, p) * inv; (u < 0 || u > 1) && return (Inf, 0.0, 0.0)
    q = cross(s, T.e1); v = dot(d, q) * inv; (v < 0 || u + v > 1) && return (Inf, 0.0, 0.0)
    t = dot(T.e2, q) * inv; t > 1e-7 ? (t, u, v) : (Inf, 0.0, 0.0)
end
function in_tile(x, y)
    ax, ay = abs(x) - (TILE_HALF - TILE_R), abs(y) - (TILE_HALF - TILE_R)
    ax <= 0 || ay <= 0 ? (abs(x) <= TILE_HALF && abs(y) <= TILE_HALF) : ax^2 + ay^2 <= TILE_R^2
end
# nearest hit: (t, kind, tri index, u, v); kind 0 = miss, 1 = paper, 2 = tile
function trace(S::Paper, o::Vec, d::Vec)
    best, bi, bu, bv = Inf, 0, 0.0, 0.0
    for (i, T) in enumerate(S.tris)
        t, u, v = hit_tri(T, o, d); t < best && (best = t; bi = i; bu = u; bv = v)
    end
    best < Inf && return (best, 1, bi, bu, bv)       # paper is always seen over the tile
    tt = d.z < 0 ? -o.z / d.z : Inf
    if tt > 1e-7
        p = o + d * tt
        in_tile(p.x, p.y) && return (tt, 2, 0, 0.0, 0.0)
    end
    (Inf, 0, 0, 0.0, 0.0)
end
occluded(S, o, d, tmax) = (h = trace(S, o, d); h[2] != 0 && h[1] < tmax)

# soft drop shadow: 1 under the paper's outline, fading over `blur` outside it, shifted down by `drop`
function drop_shadow(S::Paper, x, y; blur = BLUR, drop = DROP)
    q = (x, y + drop)
    inpoly(P) = isodd(count(i -> ((a, b) = (P[i], P[mod1(i + 1, end)]);
        (a[2] > q[2]) != (b[2] > q[2]) && q[1] < a[1] + (q[2] - a[2]) * (b[1] - a[1]) / (b[2] - a[2])), eachindex(P)))
    any(inpoly, S.outline) && return 1.0
    d = minimum(S.outline) do P
        minimum(eachindex(P)) do i
            a, b = P[i], P[mod1(i + 1, end)]; e = b .- a
            h = clamp(sum((q .- a) .* e) / max(sum(e .* e), 1e-12), 0, 1)
            hypot((q .- a .- h .* e)...)
        end
    end
    (1 - smooth(min(d / blur, 1)))^1.5
end

# rolled crease: near a crease, blend toward the neighbouring facet's normal (50/50 on the line)
function shading_normal(S::Paper, T::Tri, u, v, roll = ROLL)
    x = T.r[1] .+ u .* (T.r[2] .- T.r[1]) .+ v .* (T.r[3] .- T.r[1])   # point on the unfolded sheet
    n = S.normals[T.cell]
    for (p, d, len) in S.lines
        s = cr(d, x - p); abs(s) >= roll && continue
        a = dot(d, x - p); (a < -roll || a > len + roll) && continue          # beyond the crease's ends
        m = x .- 2s .* [-d[2], d[1]]                                     # mirror across the crease
        j = findfirst(P -> inside(P, m), S.cells)
        (j === nothing || j == T.cell) && continue
        w = 0.5 + 0.5 * smooth(abs(s) / roll)
        n = normalize(n * w + S.normals[j] * (1 - w))
    end
    n
end

function cosine_dir(n::Vec, rng)
    r, φ = sqrt(rand(rng)), 2π * rand(rng)
    a = abs(n.x) > 0.9 ? Vec(0, 1, 0) : Vec(1, 0, 0)
    u = normalize(cross(a, n)); v = cross(n, u)
    normalize(u * (r * cos(φ)) + v * (r * sin(φ)) + n * sqrt(max(0, 1 - r * r)))
end
function sphere_point(rng, lpos = LPOS, lrad = LRAD)
    while true
        p = Vec(2rand(rng) - 1, 2rand(rng) - 1, 2rand(rng) - 1)
        dot(p, p) <= 1 && return lpos + p * lrad
    end
end

srgb2lin(c) = c <= 0.04045 ? c / 12.92 : ((c + 0.055) / 1.055)^2.4
lin2srgb(c) = c <= 0.0031308 ? 12.92c : 1.055c^(1 / 2.4) - 0.055
function tile_color(bg, x, y)                               # diagonal gradient, linear light
    w = clamp((x - y) / (4TILE_HALF) + 0.5, 0, 1)            # top-left → bottom-right
    a, b = hexrgb(bg[1]) ./ 255, hexrgb(bg[2]) ./ 255
    srgb2lin.(a .+ (b .- a) .* w)
end

# the light's settings are arguments: main.jl sets them, and scripts/figures.jl draws the picture with each of them off
function render(design, t; px = 512, spp = 96, seed = 7, amb = AMB, reach = REACH, roll = ROLL, lrad = LRAD, shadows = true,
                dark = DARK, blur = BLUR, drop = DROP)
    S = paper(design, t)
    lpos = hasproperty(design, :light) ? Vec(design.light...) : LPOS   # per-icon light, if set
    img = zeros(Float64, 5, px, px)          # rgb, alpha, paper coverage (grain goes on paper only)
    Threads.@threads for j in 1:px
        rng = Xoshiro(seed + j)
        for i in 1:px
            acc, hits, onpaper = (0.0, 0.0, 0.0), 0, 0
            for _ in 1:spp
                x = (i - 1 + rand(rng)) / px - 0.5; y = 0.5 - (j - 1 + rand(rng)) / px
                o, d = Vec(x, y, 5.0), Vec(0, 0, -1)
                th, kind, ti, u, v = trace(S, o, d)
                kind == 0 && continue
                hits += 1; onpaper += kind == 1
                p = o + d * th
                if kind == 2      # tile: its gradient + a soft drop shadow all around the paper
                    c = tile_color(design.bg, p.x, p.y) .* (1 - dark * drop_shadow(S, p.x, p.y; blur, drop))
                else              # paper: neutral, light falloff + AO, rolled creases
                    T = S.tris[ti]
                    g = dot(T.n, d) > 0 ? T.n * -1 : T.n
                    n = shading_normal(S, T, u, v, roll)
                    o2 = p + g * 1e-5
                    L = sphere_point(rng, lpos, lrad) - o2; dist = sqrt(dot(L, L)); L = L * (1 / dist)
                    direct = max(0, dot(n, L)) * dot(lpos, lpos) / dist^2
                    shadows && direct > 0 && dot(g, L) > 0 && occluded(S, o2, L, dist) && (direct = 0.0)
                    ao = occluded(S, o2, cosine_dir(g, rng), reach) ? 0.0 : 1.0
                    val = clamp((1 - amb) * 1.5direct + amb * ao, 0, 1.2)
                    val = 0.95 * val^1.4                      # more contrast, shade stays grey
                    c = (val, val, val) .* (1.0, 0.99, 0.97)
                end
                acc = acc .+ c
            end
            hits == 0 && continue
            img[1:3, i, j] .= acc ./ hits; img[4, i, j] = hits / spp; img[5, i, j] = onpaper / hits
        end
    end
    img
end

# tone + grain → 8-bit RGBA
function pixels(img; seed = 11, grain = GRAIN)
    _, w, h = size(img); rng = Xoshiro(seed)
    buf = Vector{UInt8}(undef, 4w * h); k = 1
    for j in 1:h, i in 1:w
        g = grain * randn(rng) * img[5, i, j]
        for ch in 1:3
            buf[k] = round(UInt8, 255clamp(lin2srgb(clamp(img[ch, i, j], 0, 1)) + g, 0, 1)); k += 1
        end
        buf[k] = round(UInt8, 255clamp(img[4, i, j], 0, 1)); k += 1
    end
    buf
end

# 8-bit RGBA → PAM → PNG via magick
function save(img, path; o...)
    _, w, h = size(img); buf = pixels(img; o...)
    mkpath(dirname(path)); pam = path * ".pam"
    open(pam, "w") do io
        write(io, "P7\nWIDTH $w\nHEIGHT $h\nDEPTH 4\nMAXVAL 255\nTUPLTYPE RGB_ALPHA\nENDHDR\n", buf)
    end
    run(`magick $pam $path`); rm(pam)
end

# self-contained page: each image embedded once, so it opens anywhere (synced folders, previews)
function page(name, frames; dir = PNG, out = OUT)        # dir: where the PNGs are, out: where the page goes
    file = lowercase(name)
    uri(f) = "data:image/png;base64," * base64encode(read(joinpath(dir, f)))
    F = [uri("$file-$(lpad(k, 2, '0')).png") for k in 1:frames]
    final = uri("$file.png")
    ts = range(0, 1, length = frames)
    figs = join(["<figure><img data-k='$k'><figcaption>t = $(round(t, digits=3))</figcaption></figure>" for (k, t) in enumerate(ts)])
    sizes = join(["<img data-k='0' width='$s' height='$s'>" for s in (256, 128, 64, 32)])
    write(joinpath(out, "$file.html"), """<!DOCTYPE html><html><head><meta charset="utf-8"><title>$name · paperboat-app-logo</title>
    <style>body{margin:0;font:13px ui-monospace,monospace;background:#f1f0ed;color:#555}
    section{display:flex;gap:24px;align-items:end;flex-wrap:wrap;padding:32px}.d{background:#1c1c1e;color:#999}
    figure{margin:0;text-align:center}figure img{width:180px}#play img{width:360px}
    input[type=range]{width:360px}</style></head><body>
    <section id="play"><div><img id="f" data-k="1"><br><input id="s" type="range" min="1" max="$frames" value="1">
    <label><input id="a" type="checkbox" checked> loop</label></div>
    <img data-k="0" width="360"></section>
    <section>$figs</section>
    <section>$sizes</section><section class="d">$sizes</section>
    <script>const F=$("[" * join(["'" * f * "'" for f in [final; F]], ",") * "]");   // F[0] = final
    document.querySelectorAll('img[data-k]').forEach(i=>i.src=F[+i.dataset.k]);
    const f=document.getElementById('f'),s=document.getElementById('s'),a=document.getElementById('a');
    const show=k=>{s.value=k;f.src=F[k]};s.oninput=()=>show(+s.value);
    let k=1,dir=1;setInterval(()=>{if(!a.checked||matchMedia('(prefers-reduced-motion: reduce)').matches)return;
    k+=dir;if(k>$frames||k<1){dir=-dir;k+=2*dir}show(k)},260);</script></body></html>""")
end

function main(name = "Articula", px = 512, spp = 96, frames = 9)
    d = appnamed(name)
    file = lowercase(name); dir = PNG
    @time save(render(d, 1.0; px, spp), joinpath(dir, "$file.png"))
    ts = range(0, 1, length = frames)
    @time for (k, t) in enumerate(ts)
        save(render(d, t; px = px ÷ 2, spp = max(spp ÷ 3, 16)), joinpath(dir, "$file-$(lpad(k, 2, '0')).png"))
    end
    page(name, frames)
    println("wrote $file.png, $frames frames, $file.html  (", Threads.nthreads(), " threads)")
end

# every app: final icon + unfolding frames, then one review page
function render_all(px = 768, spp = 96, frames = 9)
    for d in APPS
        file = lowercase(d.name); dir = PNG
        save(render(d, 1.0; px, spp), joinpath(dir, "$file.png"))
        for (k, t) in enumerate(range(0, 1, length = frames))
            save(render(d, t; px = px ÷ 2, spp = max(spp ÷ 3, 16)), joinpath(dir, "$file-$(lpad(k, 2, '0')).png"))
        end
        println("rendered ", d.name); flush(stdout)
    end
    review(frames)
end

# review.html: per app an unfolding loop (all in step) and the icon from 512 down to 16 px,
# on light and dark. Images are embedded once, so the page opens anywhere.
function review(frames = 9)
    dir = PNG
    uri(f) = "data:image/png;base64," * base64encode(read(joinpath(dir, f)))
    imgs, rows = String[], String[]
    for d in APPS
        file = lowercase(d.name); base = length(imgs)
        push!(imgs, uri("$file.png")); append!(imgs, [uri("$file-$(lpad(k, 2, '0')).png") for k in 1:frames])
        sizes = join(["<img data-k='$base' width='$s' height='$s'>" for s in (512, 256, 128, 64, 32, 16)])
        push!(rows, """<h2>$(d.name)</h2><section><img class='anim' data-base='$(base + 1)' data-k='$(base + 1)' width='256' height='256'>
          <div class='l'>$sizes</div></section><section class='d'>$sizes</section>""")
    end
    write(joinpath(OUT, "review.html"), """<!DOCTYPE html><html><head><meta charset="utf-8"><title>paperboat-app-logo · all icons</title>
    <style>body{margin:0;font:13px ui-monospace,monospace;background:#f1f0ed;color:#555}
    h2{font-weight:normal;font-size:13px;margin:0;padding:24px 32px 0}
    section{display:flex;gap:24px;align-items:end;flex-wrap:wrap;padding:16px 32px}.l{display:contents}
    .d{background:#1c1c1e}</style></head><body>
    <h2>paperboat-app-logo · all icons (loop: unfolding t = 0 → 1 and back)</h2>
    $(join(rows, "\n"))
    <script>const F=$("[" * join(["'" * f * "'" for f in imgs], ",") * "]");
    document.querySelectorAll('img[data-k]').forEach(i=>i.src=F[+i.dataset.k]);
    const A=[...document.querySelectorAll('img.anim')];let k=0,dir=1;
    if(!matchMedia('(prefers-reduced-motion: reduce)').matches)setInterval(()=>{k+=dir;if(k>=$frames||k<0){dir=-dir;k+=2*dir}
      A.forEach(i=>i.src=F[+i.dataset.base+k])},240);</script></body></html>""")
    println("wrote review.html")
end

if abspath(PROGRAM_FILE) == @__FILE__
    a = ARGS
    if get(a, 1, "") == "all"
        render_all(length(a) >= 2 ? parse(Int, a[2]) : 768, length(a) >= 3 ? parse(Int, a[3]) : 96,
                   length(a) >= 4 ? parse(Int, a[4]) : 9)
    else
        main(length(a) >= 1 ? a[1] : "Articula", length(a) >= 2 ? parse(Int, a[2]) : 512,
             length(a) >= 3 ? parse(Int, a[3]) : 96, length(a) >= 4 ? parse(Int, a[4]) : 9)
    end
end
end
