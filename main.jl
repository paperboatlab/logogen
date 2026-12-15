# The V from its creases to the finished icon. In Julix: open this folder, open main.jl and press Run.
# In a terminal: julia --project=. -t auto main.jl
# For another icon, change only the settings. Each ## starts a section that can also be run on its own, from the top down.

## Settings
name    = "V"                       # the icon's name; its files are called after it
colours = ("#e9c46a", "#b5832a")    # the tile: top left, bottom right
creases = [                         # from a point, to a point, angle in degrees: + lifts the side away from the centre, - drops it
    ((0.12, 1.0), (0.5, 0.0), 34),  #     the sheet goes from (0, 0), bottom left, to (1, 1), top right
    ((0.5, 0.0), (0.88, 1.0), 34)]

folded  = 150                       # how far the parcel is folded, in degrees
front   = Int[]                     # creases that must fold to the front, such as [1]; empty: the search decides
steps   = nothing                   # the order in which creases open, such as [[2], [1]]; nothing: the search decides

px      = 384                       # the icon's size in pixels; final quality: 768
spp     = 32                        # samples per pixel, more is less noise; final quality: 96 (with 768 px, about 4 minutes)
frames  = 9                         # pictures of the unfolding, at half the size

light   = (-0.5, 0.95, 0.55)        # the light's place: x, y, and the height above the tile
radius  = 0.14                      # the light's size; larger gives softer shadows
ambient = 0.30                      # the share of light from all around; more is flatter
roll    = 0.025                     # how soft the creases are
shadow  = 0.22                      # how dark the paper's shadow on the tile is
blur    = 0.04                      # how wide that shadow is
grain   = 0.035                     # the paper's grain; 0 is smooth

folder  = joinpath(@__DIR__, "out", "main", lowercase(name))    # where the files go; Git ignores out/main/

## Creases
using PaperboatAppLogo
design = (; name, bg = colours, creases, folded, front, steps, light)
display(sheet(design))
println(length(creases), " creases")

## Facets
display(sheet(design; facets = true))
println(length(cells(design)), " facets")

## Fold
display([draw(design, 1.0) draw(design, 1.0; yaw = -32, pitch = 28)])
low, high = extrema(v[3] for facet in faces(design, 1.0) for v in facet)
println("the paper goes from ", round(low; digits = 2), " to ", round(high; digits = 2), " of its side, measured from the centre facet")

## Plan
sides, order = plan(design)
clashes = sum(overlaps(design, t, (sides, order)) for t in 0:0.05:0.95)
println("fold sides ", sides, " (1 front, -1 behind), creases open in the order ", order)
println(clashes, " overlaps", clashes == 0 ? "" : ": the paper passes through itself, change the creases")

## Unfolding
settings = (; lrad = radius, amb = ambient, roll, dark = shadow, blur)
film = [render(design, t; px = px ÷ 2, spp = max(spp ÷ 3, 16), settings...) for t in range(0, 1; length = frames)]
display(picture(hcat(film...); grain))
println(frames, " frames of ", px ÷ 2, " px")

## Icon
seconds = @elapsed icon = render(design, 1.0; px, spp, settings...)
display(picture(icon; grain))
println("the icon: ", px, " px, ", spp, " samples per pixel, ", round(seconds; digits = 1), " s")

## Files
mkpath(folder)
file = lowercase(name)
write(joinpath(folder, "$file.png"), picture(icon; grain))
for (k, frame) in enumerate(film)
    write(joinpath(folder, "$file-$(lpad(k, 2, '0')).png"), picture(frame; grain))
end
page(name, frames; dir = folder, out = folder)
println("wrote $file.png, $frames frames and $file.html to ", relpath(folder, @__DIR__))
