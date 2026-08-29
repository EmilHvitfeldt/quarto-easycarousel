# easycarousel

A Quarto extension for image carousels with the easiest possible syntax. Write a fenced block of markdown images and get a Bootstrap carousel:

````markdown
```carousel
![First plot](img/one.png)
![Second plot](img/two.png)
![Third plot](img/three.png)
```
````

Or turn the plots of any executable cell into a carousel by adding a single cell option:

````markdown
```{r}
#| classes: carousel
plot(mpg ~ disp, data = mtcars)
plot(mpg ~ hp, data = mtcars)
```
````

This works for any engine (R, Python, Julia): every plot the cell produces becomes a slide. Image alt text is shown as the slide caption.

## Installing

```bash
quarto add emilhvitfeldt/quarto-easycarousel
```

This will install the extension under the `_extensions` subdirectory. If you're using version control, you will want to check in this directory.

## Using

Add the filter to your document or project metadata:

```yaml
filters:
  - easycarousel
```

Then use any of the three syntaxes:

- A fenced ```` ```carousel ```` block of markdown images (use `{.carousel key="value"}` to pass options)
- An executable cell with `#| classes: carousel`
- A div: `::: {.carousel}` containing images

## Options

Set options as attributes on the fenced block or div, e.g. ```` ```{.carousel autoplay="3000" fade="true"} ````:

| Option      | Default  | Description                                                  |
|-------------|----------|--------------------------------------------------------------|
| `autoplay`  | unset    | Milliseconds between auto-advances; unset = no autoplay      |
| `dots`      | `true`   | Show the dot indicators                                      |
| `arrows`    | `true`   | Show the previous/next arrows                                |
| `fade`      | `false`  | Crossfade between slides instead of sliding                  |
| `loop`      | `true`   | Cycle continuously instead of stopping at the ends           |
| `slides`    | `1`      | Number of slides visible at once                             |
| `gap`       | `1rem`   | Space between slides, any CSS length                         |
| `align`     | `center` | Snap alignment: `center`, `start`, or `end`                  |
| `thumbs`    | `false`  | Synced, clickable thumbnail strip below the carousel         |
| `vertical`  | `false`  | Vertical carousel; set the viewport height with `height`     |
| `height`    | `20rem`  | Viewport height for vertical carousels                       |
| `drag-free` | `false`  | Momentum scrolling without snapping                          |
| `lazy`      | `false`  | Add `loading="lazy"` to slide images                         |

The aliases `interval`, `indicators`, `controls`, and `wrap` from easycarousel 0.1.0 still work. Slides can be dragged with the mouse or swiped on touch screens. In non-HTML formats (PDF, Word, ...) the images are simply stacked vertically.

The carousel is powered by [Embla Carousel](https://www.embla-carousel.com) (MIT licensed), which is bundled with the extension (about 10 kB gzipped total), so no CDN or network access is needed at render or view time. It works in any HTML format, including reveal.js.

## Example

Here is the source code for a minimal example: [example.qmd](example.qmd).
