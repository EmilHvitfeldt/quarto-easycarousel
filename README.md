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

Set options as attributes on the fenced block or div, e.g. ```` ```{.carousel interval="3000" fade="true"} ````:

| Option       | Default | Description                                            |
|--------------|---------|--------------------------------------------------------|
| `interval`   | unset   | Milliseconds between auto-advances; unset = no autoplay |
| `indicators` | `true`  | Show the dot indicators                                |
| `controls`   | `true`  | Show the previous/next arrows                          |
| `fade`       | `false` | Crossfade between slides instead of sliding            |
| `wrap`       | `true`  | Cycle continuously instead of stopping at the ends     |

The carousel uses the Bootstrap component already bundled with Quarto's HTML format, so no extra JavaScript is shipped. In non-HTML formats (PDF, Word, ...) the images are simply stacked vertically.

## Example

Here is the source code for a minimal example: [example.qmd](example.qmd).
