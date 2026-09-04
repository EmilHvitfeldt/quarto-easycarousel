# easycarousel

A Quarto extension for carousels with the easiest possible syntax. Write a fenced block of markdown images and get a swipeable, draggable carousel:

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

**[Live demo](https://emilhvitfeldt.github.io/quarto-easycarousel/)**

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
  - quarto
```

(The `quarto` entry makes easycarousel run before Quarto's own filters; it is only required for cross-reference support, plain `filters: [easycarousel]` works for everything else.)

Then use any of the three syntaxes:

- A fenced ```` ```carousel ```` block of markdown images (use `{.carousel key="value"}` to pass options)
- An executable cell with `#| classes: carousel`
- A div: `::: {.carousel}`

### Slides beyond images

In the div form, each top-level block becomes a slide, so slides can hold tables, code blocks, or any content. Group multi-block slides with nested divs:

```markdown
::: {.carousel}
![](plot.png)

| a | b |
|---|---|
| 1 | 2 |

::: {}
### A grouped slide
With text below the heading.
:::

:::
```

This includes interactive content: OJS cells inside a carousel div hydrate normally and the carousel adapts to their size automatically.

### Cross-references

Give the block an id starting with `fig-` and a `caption`, and reference it like any figure:

````markdown
```{#fig-gallery .carousel caption="Three views of the data."}
![](one.png)
![](two.png)
```

As seen in @fig-gallery ...
````

### Before/after comparison

`compare="true"` with exactly two images produces a draggable comparison slider instead of a carousel:

````markdown
```{.carousel compare="true"}
![](before.png)
![](after.png)
```
````

### Marquee

`marquee="true"` gives a strip that scrolls by itself, the way logo tickers do, with no arrows or dots. The slides are laid out twice so the loop is seamless, and hovering pauses it:

````markdown
```{.carousel marquee="true" height="5rem" speed="25s"}
![](logo-one.png)
![](logo-two.png)
![](logo-three.png)
```
````

`direction="right"` reverses it, `pause="false"` keeps it moving under the pointer, and `edges="false"` drops the faded edges.

### reveal.js

Works in `format: revealjs` out of the box. Carousels participate in fragment navigation by default: pressing next steps through the carousel's slides before the presentation advances. Opt out per carousel with `fragment="false"`. In reveal's PDF export mode (`?print-pdf`) each carousel renders as a static grid of all its slides, so handouts don't lose content.

## Options

Set options as attributes on the fenced block or div, e.g. ```` ```{.carousel autoplay="3000" fade="true"} ````. Project- or document-wide defaults go under the `easycarousel` metadata key:

```yaml
easycarousel:
  dots: false
  gap: "0.5rem"
```

| Option      | Default  | Description                                                  |
|-------------|----------|--------------------------------------------------------------|
| `autoplay`  | unset    | Milliseconds between auto-advances; unset = no autoplay      |
| `dots`      | `true`   | Show the dot indicators                                      |
| `arrows`    | `true`   | Show the previous/next arrows                                |
| `fade`      | `false`  | Crossfade between slides instead of sliding                  |
| `loop`      | `true`   | Cycle continuously instead of stopping at the ends           |
| `slides`    | `1`      | Number of slides visible at once                             |
| `slides-sm` `-md` `-lg` `-xl` | unset | Slides per view from 576/768/992/1200px viewport width up |
| `gap`       | `1rem`   | Space between slides, any CSS length                         |
| `align`     | `center` | Snap alignment: `center`, `start`, or `end`                  |
| `thumbs`    | `false`  | Synced, clickable thumbnail strip below the carousel         |
| `vertical`  | `false`  | Vertical carousel; set the viewport height with `height`     |
| `height`    | `20rem`  | Viewport height for vertical carousels                       |
| `drag-free` | `false`  | Momentum scrolling without snapping                          |
| `effect`    | unset    | Scroll-linked effect: `scale`, `opacity`, `parallax`, or `coverflow` |
| `lazy`      | `false`  | Add `loading="lazy"` to slide images                         |
| `lightbox`  | `false`  | Slide images open in Quarto's lightbox                       |
| `caption`   | unset    | Figure caption (enables crossrefs with a `#fig-` id)         |
| `compare`   | `false`  | Before/after slider (requires exactly two images)            |
| `marquee`   | `false`  | Continuously scrolling strip instead of a carousel           |
| `speed`     | `40s`    | Seconds for one full loop of a marquee                       |
| `direction` | `left`   | Marquee scroll direction: `left` or `right`                  |
| `pause`     | `true`   | Pause a marquee while the pointer is over it                 |
| `edges`     | `true`   | Fade out a marquee's left and right edges                    |
| `fragment`  | reveal.js: `true` | Step through slides as reveal.js fragments          |

## Accessibility

Carousels are marked up as `region`/`carousel` landmarks with per-slide labels, the viewport is keyboard-focusable and responds to arrow keys, and autoplay plus scroll effects are disabled when the user prefers reduced motion.

## Details

Powered by [Embla Carousel](https://www.embla-carousel.com) (MIT licensed), bundled with the extension (about 10 kB gzipped total), so no CDN or network access is needed at render or view time. In non-HTML formats (PDF, Word, ...) the slides are simply stacked vertically.

Full documentation with live examples: [emilhvitfeldt.github.io/quarto-easycarousel](https://emilhvitfeldt.github.io/quarto-easycarousel/). The site source is [index.qmd](index.qmd) plus [examples/basic.qmd](examples/basic.qmd) and [examples/revealjs.qmd](examples/revealjs.qmd).
