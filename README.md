> [!NOTE]
> Versions before 1.0.0 are pre-release software and may change.

# paperboat-app-logo

The icons of the [Paperboat](https://github.com/paperboatlab/paperboat) apps, folded and ray-traced by a small Julia program. Each icon is one square sheet of paper on a coloured tile, creased so that the folds show the app's initial. The program computes the folds, draws the icon at any size, and draws the frames of the sheet unfolding from a parcel.

![The four app icons: S, J, A and M](images/icons.png)

The finished pictures are in [`out/png/`](out/png).

## Run

Start with [`main.jl`](main.jl): it makes one icon, a V, from its creases to the finished pictures. All its settings are at the top. Open this folder in [Julix](https://github.com/paperboatlab/julix), open `main.jl` and press **Run**, or use a terminal with Julia 1.11:

```sh
julia --project=. -t auto main.jl                     # the V, into out/main/v/
```

The icons of the apps also need ImageMagick 7:

```sh
julia -t auto src/render.jl all 768 96 9              # every icon and its frames, into out/png/
julia --project=. -e 'using Pkg; Pkg.test()'          # the tests
```

## Read

The whole repository is a [Malachite](https://github.com/paperboatlab/malachite) hub that explains how the program works. To open it, clone the repository, choose **File > Open folder…** in Malachite and pick the folder. For the book view, press Ctrl K and choose **Open in reader**. The chapters also read on GitHub:

- [Introduction](index.md): the input and the output
- [Architecture](architecture.md): the stages and the data between them
- [Geometry](geometry.md): the sheet, the creases, the facets
- [Folding](folding.md): from angles to corners in space
- [Unfolding](unfolding.md): the plan, the overlap test, the centring
- [Ray tracing](ray-tracing/index.md): [Scene](ray-tracing/scene.md), [Light](ray-tracing/light.md), [Tile](ray-tracing/tile.md), [Samples](ray-tracing/samples.md)
- [Output](output.md): tone, grain, PNG files, pages
- [Usage](usage.md): commands, settings, tests
- [New icon](new-icon.md): `main.jl`, its settings, and another letter

## CI

[![ci](https://github.com/paperboatlab/paperboat-app-logo/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/paperboatlab/paperboat-app-logo/actions/workflows/ci.yml?query=branch%3Amain)

## Licence

GNU General Public License version 3 only (see [LICENSE](LICENSE)).
