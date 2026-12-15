# Runs a note's cells as Malachite does: its julia blocks and the .jl files it embeds, from top to bottom, in the note's
# folder, in one module. Run: julia --project=. test/cells.jl <note.md>. It fails when a cell fails or a julia block shows nothing.
note = abspath(ARGS[1])
session = Module(:Session)
Core.eval(session, :(include(path) = Base.include($session, path)))
found = collect(eachmatch(r"^```julia\n(.*?)^```$|^!\[\[(\S+\.jl)\]\]$"ms, read(note, String)))
delete!(task_local_storage(), :SOURCE_PATH)            # an include looks in the folder the cell runs in
total = @elapsed for (k, m) in enumerate(found)
    card = m[2] !== nothing
    file = card ? joinpath(dirname(note), m[2]) : note
    cd(dirname(file))
    value = Base.include_string(session, card ? read(file, String) : m[1], "$(basename(note)), cell $k")
    card && continue
    value === nothing && error("$(basename(note)), cell $k shows nothing")
    shown = [m for m in (MIME"image/svg+xml"(), MIME"image/png"(), MIME"text/plain"()) if Base.invokelatest(showable, m, value)][1]
    out = Base.invokelatest(repr, shown, value; context = :limit => true)
    haskey(ENV, "SHOW") && println(k, ": ", out isa String && length(out) < 2000 ? out : "$shown, $(length(out)) bytes")
end
println(rpad(relpath(note, dirname(@__DIR__)), 24), length(found), " cells, ", round(total, digits = 1), " s")
