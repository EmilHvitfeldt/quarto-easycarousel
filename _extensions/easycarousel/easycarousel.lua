-- easycarousel: turn simple blocks of images into a Bootstrap carousel
--
-- Two supported syntaxes:
--
-- 1. A fenced block of markdown images:
--
--    ```{carousel}
--    ![](one.png)
--    ![](two.png)
--    ```
--
-- 2. An executable cell whose output should become a carousel:
--
--    ```{r}
--    #| classes: carousel
--    plot(mpg ~ disp)
--    plot(mpg ~ hp)
--    ```
--
-- Options (attributes on the fenced block, e.g. ```{carousel interval="3000"}):
--   interval    ms between auto-advances; unset/absent means no autoplay
--   indicators  "false" to hide the dot indicators
--   controls    "false" to hide the prev/next arrows
--   fade        "true" for crossfade instead of slide
--   wrap        "false" to stop at the last slide instead of cycling

local counter = 0
local deps_added = false

local function ensure_deps()
  if deps_added or not quarto.doc.is_format("html:js") then
    return
  end
  deps_added = true
  quarto.doc.add_html_dependency({
    name = "easycarousel",
    version = "0.1.0",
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

local function build_carousel(images, attrs)
  counter = counter + 1
  local id = "easycarousel-" .. counter

  local interval = attrs["interval"]
  local show_indicators = truthy(attrs["indicators"], true)
  local show_controls = truthy(attrs["controls"], true)
  local fade = truthy(attrs["fade"], false)
  local wrap = truthy(attrs["wrap"], true)

  local ride = interval and ' data-bs-ride="carousel"' or ""
  local html = {}

  table.insert(html, string.format(
    '<div id="%s" class="carousel slide easycarousel%s"%s%s>',
    id, fade and " carousel-fade" or "", ride,
    wrap and "" or ' data-bs-wrap="false"'))

  if show_indicators and #images > 1 then
    table.insert(html, '<div class="carousel-indicators">')
    for i = 1, #images do
      table.insert(html, string.format(
        '<button type="button" data-bs-target="#%s" data-bs-slide-to="%d"%s aria-label="Slide %d"></button>',
        id, i - 1, i == 1 and ' class="active" aria-current="true"' or "", i))
    end
    table.insert(html, '</div>')
  end

  table.insert(html, '<div class="carousel-inner">')

  local blocks = pandoc.Blocks({})
  blocks:insert(pandoc.RawBlock("html", table.concat(html, "\n")))

  for i, img in ipairs(images) do
    local item_interval = interval and string.format(' data-bs-interval="%s"', interval) or ""
    blocks:insert(pandoc.RawBlock("html", string.format(
      '<div class="carousel-item%s"%s>', i == 1 and " active" or "", item_interval)))
    img.classes:insert("d-block")
    img.classes:insert("w-100")
    local caption = pandoc.utils.stringify(img.caption)
    blocks:insert(pandoc.Plain({ img }))
    if caption ~= "" then
      blocks:insert(pandoc.RawBlock("html",
        '<div class="carousel-caption d-none d-md-block"><p>' ..
        caption .. '</p></div>'))
    end
    blocks:insert(pandoc.RawBlock("html", '</div>'))
  end

  blocks:insert(pandoc.RawBlock("html", '</div>'))

  if show_controls and #images > 1 then
    blocks:insert(pandoc.RawBlock("html", string.format([[
<button class="carousel-control-prev" type="button" data-bs-target="#%s" data-bs-slide="prev">
  <span class="carousel-control-prev-icon" aria-hidden="true"></span>
  <span class="visually-hidden">Previous</span>
</button>
<button class="carousel-control-next" type="button" data-bs-target="#%s" data-bs-slide="next">
  <span class="carousel-control-next-icon" aria-hidden="true"></span>
  <span class="visually-hidden">Next</span>
</button>]], id, id)))
  end

  blocks:insert(pandoc.RawBlock("html", '</div>'))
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
  if not el.classes:includes("carousel") and not el.classes:includes("{carousel}") then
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
