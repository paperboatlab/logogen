# Samples

This step takes the colours of a pixel's samples and returns the pixel. The array that `render` returns has five numbers per pixel:

```.jl
img[1:3, i, j] .= acc ./ hits; img[4, i, j] = hits / spp; img[5, i, j] = onpaper / hits
```

- **Colour**: the mean over the samples that hit something.
- **Alpha**: the share of samples that hit something. Along the edge of the tile it lies between 0 and 1, which makes the edge smooth.
- **Paper**: the share of the hits that met paper. The [grain](../output.md#grain) uses it.

## Noise

Every sample draws its own point in the pixel, point on the light and ambient direction. The mean of $N$ samples differs from the true value by an error that falls with the root of $N$:

$$\text{error} \propto \frac{1}{\sqrt{N}}$$

Four times the samples halve the noise and take four times as long. This is the J at 128 px, enlarged, with 1, 4, 16 and 96 samples per pixel:

![The J with 1, 4, 16 and 96 samples per pixel](../images/samples.png)

The icons are made with 96 samples per pixel. The unfolding frames use a third of that, and never fewer than 16, since they are half as large and shown in motion.

## Cost

A sample on paper traces three rays: from the camera, to the light, and for the occlusion. Each is tested against every triangle. A 768 px icon has $768^2 \cdot 96$, about 57 million samples, and more than a third of them meet paper. The time grows with the number of samples and with the square of the picture's size.
