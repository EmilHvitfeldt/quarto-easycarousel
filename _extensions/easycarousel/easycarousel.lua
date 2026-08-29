-- easycarousel: turn simple blocks of images into an Embla carousel
--
-- Three supported syntaxes:
--
-- 1. A fenced block of markdown images:
--
--    ```carousel
--    ![](one.png)
--    ![](two.png)
--    ```
--
--    Use `{.carousel key="value"}` to pass options.
--
-- 2. An executable cell whose plots should become a carousel:
--
--    ```{r}
--    #| classes: carousel
--    plot(mpg ~ disp)
--    plot(mpg ~ hp)
--    ```
--
-- 3. A div: ::: {.carousel}
--
-- Options (attributes on the fenced block or div):
--   autoplay   ms between auto-advances; unset means no autoplay
--   interval   alias for autoplay (kept for backwards compatibility)
--   dots       "false" to hide the dot indicators (alias: indicators)
--   arrows     "false" to hide the prev/next arrows (alias: controls)
--   fade       "true" for crossfade instead of slide
--   loop       "false" to stop at the ends instead of cycling (alias: wrap)
--   slides     number of slides visible at once (default 1)
--   gap        space between slides, any CSS length (default "1rem")
--   align      snap alignment: "center" (default), "start", or "end"
--   thumbs     "true" for a synced thumbnail strip below the carousel
--   vertical   "true" for a vertical carousel
--   height     viewport height, required for vertical (default "20rem")
--   drag-free  "true" for momentum scrolling without snapping
--   lazy       "true" to add loading="lazy" to slide images

local counter = 0
local deps_added = false

local function ensure_deps()
  if deps_added or not quarto.doc.is_format("html:js") then
    return
  end
  deps_added = true
  quarto.doc.add_html_dependency({
    name = "easycarousel",
    version = "0.2.0",
    scripts = {
      "embla-carousel.umd.js",
      "embla-carousel-autoplay.umd.js",
      "embla-carousel-fade.umd.js",
      "easycarousel.js"
    },
    stylesheets = { "easycarousel.css" }
  })
end

local function get_images(blocks)
  local images = {}
  blocks:walk({
    Image = function(img)
      table.insert(images, img)
    end
  })
  return images
end

local function truthy(value, default)
  if value == nil then
    return default
  end
  return value ~= "false" and value ~= "no"
end

local function build_options(attrs)
  local autoplay = attrs["autoplay"] or attrs["interval"]
  return {
    autoplay = autoplay and tonumber(autoplay) or false,
    dots = truthy(attrs["dots"] or attrs["indicators"], true),
    arrows = truthy(attrs["arrows"] or attrs["controls"], true),
    fade = truthy(attrs["fade"], false),
    loop = truthy(attrs["loop"] or attrs["wrap"], true),
    align = attrs["align"] or "center",
    thumbs = truthy(attrs["thumbs"], false),
    vertical = truthy(attrs["vertical"], false),
    dragFree = truthy(attrs["drag-free"], false)
  }
end

local function build_carousel(images, attrs)
  counter = counter + 1
  local id = "easycarousel-" .. counter
  local opts = build_options(attrs)

  local slides = tonumber(attrs["slides"]) or 1
  local gap = attrs["gap"] or "1rem"
  local height = attrs["height"] or "20rem"
  local lazy = truthy(attrs["lazy"], false)

  local style = string.format("--ec-slides: %d; --ec-gap: %s;", slides, gap)
  if opts.vertical then
    style = style .. string.format(" --ec-height: %s;", height)
  end

  local blocks = pandoc.Blocks({})
  blocks:insert(pandoc.RawBlock("html", string.format(
    '<div id="%s" class="easycarousel%s" data-options="%s" style="%s">\n' ..
    '<div class="easycarousel__viewport">\n<div class="easycarousel__container">',
    id,
    opts.vertical and " easycarousel--vertical" or "",
    quarto.json.encode(opts):gsub('"', "&quot;"),
    style)))

  for _, img in ipairs(images) do
    blocks:insert(pandoc.RawBlock("html", '<div class="easycarousel__slide">'))
    if lazy then
      img.attributes["loading"] = "lazy"
    end
    local caption = pandoc.utils.stringify(img.caption)
    blocks:insert(pandoc.Plain({ img }))
    if caption ~= "" then
      blocks:insert(pandoc.RawBlock("html",
        '<div class="easycarousel__caption">' .. caption .. '</div>'))
    end
    blocks:insert(pandoc.RawBlock("html", '</div>'))
  end

  blocks:insert(pandoc.RawBlock("html", '</div>\n</div>\n</div>'))
  return blocks
end

local function images_fallback(images)
  -- non-HTML formats: stack the images vertically
  local blocks = pandoc.Blocks({})
  for _, img in ipairs(images) do
    blocks:insert(pandoc.Para({ img }))
  end
  return blocks
end

local function attrs_table(attributes)
  local t = {}
  for k, v in pairs(attributes) do
    t[k] = v
  end
  return t
end

local function render(images, attrs)
  if #images == 0 then
    return nil
  end
  if quarto.doc.is_format("html:js") then
    ensure_deps()
    return build_carousel(images, attrs)
  end
  return images_fallback(images)
end

function CodeBlock(el)
  if not el.classes:includes("carousel") then
    return nil
  end
  local parsed = pandoc.read(el.text, "markdown").blocks
  return render(get_images(parsed), attrs_table(el.attributes))
end

function Div(el)
  if not el.classes:includes("carousel") then
    return nil
  end
  return render(get_images(el.content), attrs_table(el.attributes))
end
