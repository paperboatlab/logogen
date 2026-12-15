"""
    PaperboatAppLogo

Folds and ray-traces the icons of the Paperboat apps: one square sheet of paper per app, creased into the app's
initial. `fold.jl` folds the sheet, `render.jl` draws it with light, `picture.jl` shows either in a note or in Julix. Both
`fold.jl` and `render.jl` also run as scripts, which write the files in `out/`. See the README.
"""
module PaperboatAppLogo
include("render.jl")
include("picture.jl")
using .Render: Vec, appnamed, cosine_dir, drop_shadow, lin2srgb, page, paper, render, sphere_point, srgb2lin, tile_color, trace
using .Render.Fold: DESIGNS, cells, centring, cfaces, faces, overlaps, plan, tree
using .Pictures: draw, picture, sheet

export DESIGNS, appnamed, cells, tree, plan, faces, cfaces, overlaps, centring                  # the folding
export Vec, paper, trace, render, sphere_point, cosine_dir, tile_color, drop_shadow, lin2srgb, srgb2lin   # the light
export sheet, draw, picture, page                                                              # what a note shows, what main.jl writes

# Julia keeps compiled code of what runs while it first compiles the module: a small run here makes every later first run quick
if ccall(:jl_generating_output, Cint, ()) == 1
    let d = appnamed("Julix")
        repr(MIME"image/svg+xml"(), [sheet(d; facets = true) draw(d, 0.5)])
        repr(MIME"image/png"(), picture(render(d, 1.0; px = 8, spp = 1)))
        overlaps(d, 0.0, plan(d))
    end
    empty!(Render.Fold.PLANS); empty!(Render.Fold.CENTRING)
end
end
