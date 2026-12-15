# The checks the designs rely on. Run (from the repository's root): julia --project=. test/runtests.jl
# (or `julia --project=. -e 'using Pkg; Pkg.test()'`). A new design in DESIGNS is covered by every check.
using Test, LinearAlgebra
include(joinpath(@__DIR__, "..", "src", "render.jl"))        # brings in fold.jl

@testset "letters: unfold without the paper passing through itself" begin
    for d in DESIGNS
        @test sum(overlaps(d, t, plan(d)) for t in 0:0.05:0.95) == 0
    end
end

@testset "centring: one axis, smooth, ends on the design" begin
    for d in DESIGNS
        ax, off = centring(d.name, t -> faces(d, t))
        @test abs(off(1.0)) < 1e-12
        @test maximum(abs.(diff([off(t) for t in 0:0.01:1]))) < 0.02
    end
    @test centring("Articula", t -> faces(DESIGNS[3], t))[1] == 2         # the A moves vertically
    @test centring("Julix", t -> faces(DESIGNS[2], t))[1] == 1            # the J horizontally
end

@testset "ray tracer: a small render of every icon" begin
    for d in DESIGNS
        img = render(d, 1.0; px = 32, spp = 4)
        @test size(img) == (5, 32, 32)
        @test img[4, 1, 1] == 0                                           # beyond the tile's rounded corner
        @test img[4, 16, 16] == 1                                         # the tile's middle is covered
        @test any(>(0.5), img[5, :, :])                                   # paper lies on the tile
        @test all(0 .<= img[1:3, :, :] .<= 1.3)                           # linear light, within what the tone step clips
        @test img == render(d, 1.0; px = 32, spp = 4)                     # the same seed gives the same picture
        @test maximum(abs.(render(d, 0.0; px = 32, spp = 4) .- img)) > 0.05   # t = 0, the parcel, is another picture
    end
end

@testset "notes: the code they show is the code in the source files" begin
    root = joinpath(@__DIR__, "..")
    bare(s) = strip.(Base.split(s, '\n'))                                 # fold.jl has a `split` of its own
    source = reduce(vcat, [bare(read(joinpath(root, f), String)) for f in ("src/fold.jl", "src/render.jl", "scripts/figures.jl")])
    joined = join(source, '\n')
    notes = [joinpath(dir, f) for (dir, _, files) in walkdir(root) for f in files if endswith(f, ".md")]
    for note in notes, m in eachmatch(r"^```\.jl\n(.*?)^```$"ms, read(note, String))
        code = strip(join(bare(m[1]), '\n'))
        found = occursin(code, joined) || occursin(chopsuffix(code, "])"), joined)   # a design's end differs by its place
        found || @warn "not in the source" note code
        @test found
    end
end
