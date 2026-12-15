# Output

This stage takes the picture from the ray tracer and writes the files: a PNG for the icon and one for each frame, and pages to look at them.

## Tone

The ray tracer computes in linear light, where twice the number is twice the light. A screen expects sRGB values, which give dark tones more room. For a linear value $c$ from 0 to 1:

$$f(c) = \begin{cases} 12.92 c & c \le 0.0031308 \cr 1.055 c^{1/2.4} - 0.055 & \text{otherwise} \end{cases}$$

```julia
using PaperboatAppLogo
[c => round(lin2srgb(c); digits = 2) for c in (0.0, 0.05, 0.2, 0.5, 1.0)]
```

## Grain

The paper then gets a fine grey grain, as on film: one random number per pixel, the same for red, green and blue. `GRAIN` = 0.035 is its strength, and the tile gets none. Here it is three times as strong. Set it to 0 to turn it off:

```julia
J = appnamed("Julix")
img = render(J, 1.0; px = 192, spp = 16)
picture(img; grain = 0.1)
```

The crease of the J, enlarged two times, without and with the grain of the icons:

![The crease of the J without and with grain](images/grain.png)

## PNG

`save` rounds the values to 8 bits and gives them to ImageMagick, which writes the PNG. Outside the tile the icon is transparent, so it can lie on any background. This is the J at 256, 128, 64, 32 and 16 px on a light and on a dark one:

![The J at five sizes, on light and on dark](images/sizes.png)

## Frames

The unfolding has nine frames by default, evenly spaced from `t = 0` to `t = 1`. They are half the icon's size. The last one shows the finished icon.

All pictures in `out/png/` are made with the same settings, so that the four icons look alike. After a change to a setting, all of them are rendered again.

## Pages

`page` writes `out/<app>.html`: the unfolding as a loop with a slider, the single frames, and the icon at several sizes on light and on dark. `review` writes `out/review.html`, the same for all apps. The pictures are inside the HTML file, so a page can be moved or sent by itself.
