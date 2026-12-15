# Output

This stage takes the linear picture and writes the files: a PNG for the icon and one for each frame, and pages to look at them.

## Tone

A screen expects sRGB values, so `save` converts each linear value $c$, cut to the range 0 to 1:

$$f(c) = \begin{cases} 12.92 c & c \le 0.0031308 \cr 1.055 c^{1/2.4} - 0.055 & \text{otherwise} \end{cases}$$

## Grain

The paper then gets film grain: one random number $z$ per pixel from the normal distribution, the same for red, green and blue, so the grain is grey.

$$v = f(c) + 0.035 z m$$

0.035 is `GRAIN`, and $m$ is the share of paper in the pixel, so the tile stays clean. The grain is added after the tone step because it belongs to the picture and not to the light: in display values it is equally strong in bright and in dark places.

The crease of the J, enlarged two times, without and with grain:

![The crease of the J without and with grain](images/grain.png)

```.jl
g = grain * randn(rng) * img[5, i, j]
for ch in 1:3
    buf[k] = round(UInt8, 255clamp(lin2srgb(clamp(img[ch, i, j], 0, 1)) + g, 0, 1)); k += 1
end
buf[k] = round(UInt8, 255clamp(img[4, i, j], 0, 1)); k += 1
```

## PNG

The values are rounded to 8 bits, with the alpha as fourth channel, and written as a PAM file, which is a short header followed by the raw bytes. ImageMagick turns it into the PNG, and the PAM file is deleted.

Outside the tile the icon is transparent, so it can lie on any background. This is the J at 256, 128, 64, 32 and 16 px on a light and on a dark one:

![The J at five sizes, on light and on dark](images/sizes.png)

## Frames

The unfolding has nine frames by default, evenly spaced in `t`: frame $k$ shows $t = (k - 1) / 8$. Frames are half the icon's size. The last one shows the finished icon.

All pictures in `out/png/` are made by one run with the same settings, so that the four icons look alike. After a change to a setting, all of them are rendered again.

## Pages

`page` writes `out/<app>.html`: the unfolding as a loop with a slider, the single frames, and the icon from 256 to 32 px on light and on dark. `review` writes `out/review.html`, with all apps moving in step and each icon from 512 to 16 px. The pictures are inside the HTML file, so a page can be moved or sent by itself.
