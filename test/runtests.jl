# The checks the designs rely on. Run (from the repository's root): julia --project=. test/runtests.jl
# (or `julia --project=. -e 'using Pkg; Pkg.test()'`). A new design in DESIGNS is covered by every check.
using Test, LinearAlgebra
using PaperboatAppLogo
using PaperboatAppLogo.Pictures: libz
using PaperboatAppLogo.Render: pixels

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

@testset "pictures: a PNG that holds the render's pixels" begin
    img = render(DESIGNS[2], 1.0; px = 24, spp = 2)
    png = repr(MIME"image/png"(), picture([img img]; grain = 0))
    @test png[1:8] == b"\x89PNG\r\n\x1a\n"
    number(i) = Int(ntoh(reinterpret(UInt32, png[i:i+3])[1]))
    chunks, i = Dict{String,Vector{UInt8}}(), 9
    while i < length(png)                                                 # length, name, data, checksum
        n = number(i); body = png[i+4:i+7+n]
        @test ccall((:crc32, libz), Culong, (Culong, Ptr{UInt8}, Cuint), 0, body, length(body)) == number(i + 8 + n)
        chunks[String(body[1:4])] = body[5:end]; i += 12 + n
    end
    @test (number(17), number(21)) == (48, 24)                            # two pictures side by side
    rows = zeros(UInt8, 24 * (1 + 4 * 48)); n = Ref{Culong}(length(rows))
    @test ccall((:uncompress, libz), Cint, (Ptr{UInt8}, Ref{Culong}, Ptr{UInt8}, Culong), rows, n, chunks["IDAT"], length(chunks["IDAT"])) == 0
    @test vec(reshape(rows, :, 24)[2:end, :]) == pixels([img img]; grain = 0)
    both = [sheet(DESIGNS[1]) draw(DESIGNS[2], 1.0)]
    @test startswith(repr(MIME"image/svg+xml"(), both), "<svg ") && both.width == 532
end

@testset "main.jl: from the creases to the files, small" begin
    root = normpath(joinpath(@__DIR__, "..")); folder = mktempdir()
    code = read(joinpath(root, "main.jl"), String)
    for (setting, value) in ("px" => "48", "spp" => "2", "frames" => "3", "folder" => repr(folder))
        @test count(Regex("^$setting *=", "m"), code) == 1
        code = replace(code, Regex("^$setting *=.*\$", "m") => "$setting = $value")
    end
    include_string(Module(), code, joinpath(root, "main.jl"))
    @test sort(readdir(folder)) == ["v-01.png", "v-02.png", "v-03.png", "v.html", "v.png"]
end

# Malachite runs a note's cells from top to bottom in the note's folder; a new Julia per note finds a cell that needs another note's
@testset "notes: every cell runs" begin
    root = normpath(joinpath(@__DIR__, ".."))
    notes = [joinpath(dir, f) for (dir, _, files) in walkdir(root) for f in files if endswith(f, ".md")]
    @test length(notes) >= 13
    for note in notes
        @test !occursin(r"^```\.?jl\b"m, read(note, String))                # a Julia block is fenced as julia: only then it is a cell
        cmd = `$(Base.julia_cmd()) --startup-file=no --project=$root $(joinpath(@__DIR__, "cells.jl")) $note`
        @test success(pipeline(addenv(cmd, "JULIA_LOAD_PATH" => "@:@stdlib"); stdout, stderr))
    end
end
