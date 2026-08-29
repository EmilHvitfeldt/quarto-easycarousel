/* easycarousel: initialize Embla on every .easycarousel element */
(function () {
  "use strict";

  function makeButton(className, label, svgPath) {
    var btn = document.createElement("button");
    btn.type = "button";
    btn.className = className;
    btn.setAttribute("aria-label", label);
    btn.innerHTML =
      '<svg viewBox="0 0 24 24" aria-hidden="true"><path fill="none" stroke="currentColor" stroke-width="2.5" stroke-linecap="round" stroke-linejoin="round" d="' +
      svgPath + '"/></svg>';
    return btn;
  }

  function addArrows(root, embla, vertical) {
    var prev = makeButton(
      "easycarousel__arrow easycarousel__arrow--prev",
      "Previous slide",
      vertical ? "M6 14l6-6 6 6" : "M14 6l-6 6 6 6");
    var next = makeButton(
      "easycarousel__arrow easycarousel__arrow--next",
      "Next slide",
      vertical ? "M6 10l6 6 6-6" : "M10 6l6 6-6 6");
    prev.addEventListener("click", function () { embla.scrollPrev(); });
    next.addEventListener("click", function () { embla.scrollNext(); });
    root.appendChild(prev);
    root.appendChild(next);

    function update() {
      prev.disabled = !embla.canScrollPrev();
      next.disabled = !embla.canScrollNext();
    }
    embla.on("select", update).on("init", update).on("reInit", update);
    update();
  }

  function addDots(root, embla) {
    var wrap = document.createElement("div");
    wrap.className = "easycarousel__dots";
    root.appendChild(wrap);
    var dots = [];

    function build() {
      wrap.innerHTML = "";
      dots = embla.scrollSnapList().map(function (_, i) {
        var dot = document.createElement("button");
        dot.type = "button";
        dot.className = "easycarousel__dot";
        dot.setAttribute("aria-label", "Go to slide " + (i + 1));
        dot.addEventListener("click", function () { embla.scrollTo(i); });
        wrap.appendChild(dot);
        return dot;
      });
    }

    function update() {
      var selected = embla.selectedScrollSnap();
      dots.forEach(function (dot, i) {
        dot.classList.toggle("easycarousel__dot--selected", i === selected);
      });
    }

    build();
    update();
    embla.on("select", update).on("reInit", function () { build(); update(); });
  }

  function addThumbs(root, embla) {
    var images = root.querySelectorAll(".easycarousel__slide img");
    if (!images.length) return;

    var thumbsRoot = document.createElement("div");
    thumbsRoot.className = "easycarousel__thumbs";
    var container = document.createElement("div");
    container.className = "easycarousel__thumbs-container";
    thumbsRoot.appendChild(container);
    root.appendChild(thumbsRoot);

    var thumbs = Array.prototype.map.call(images, function (img, i) {
      var btn = document.createElement("button");
      btn.type = "button";
      btn.className = "easycarousel__thumb";
      btn.setAttribute("aria-label", "Go to slide " + (i + 1));
      var copy = img.cloneNode(false);
      copy.removeAttribute("id");
      btn.appendChild(copy);
      container.appendChild(btn);
      btn.addEventListener("click", function () { embla.scrollTo(i); });
      return btn;
    });

    var thumbsEmbla = EmblaCarousel(thumbsRoot, {
      containScroll: "keepSnaps",
      dragFree: true
    });

    function update() {
      var selected = embla.selectedScrollSnap();
      thumbs.forEach(function (thumb, i) {
        thumb.classList.toggle("easycarousel__thumb--selected", i === selected);
      });
      thumbsEmbla.scrollTo(selected);
    }
    embla.on("select", update).on("reInit", update);
    update();
  }

  function init(root) {
    var viewport = root.querySelector(".easycarousel__viewport");
    if (!viewport) return;
    var opts = JSON.parse(root.dataset.options || "{}");

    var plugins = [];
    if (opts.autoplay) {
      plugins.push(EmblaCarouselAutoplay({
        delay: opts.autoplay,
        stopOnInteraction: false,
        stopOnMouseEnter: true
      }));
    }
    if (opts.fade) plugins.push(EmblaCarouselFade());

    var embla = EmblaCarousel(viewport, {
      loop: opts.loop,
      align: opts.align,
      axis: opts.vertical ? "y" : "x",
      dragFree: opts.dragFree
    }, plugins);

    if (opts.arrows) addArrows(root, embla, opts.vertical);
    if (opts.dots) addDots(root, embla);
    if (opts.thumbs) addThumbs(root, embla);
  }

  function initAll() {
    document.querySelectorAll(".easycarousel").forEach(init);
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", initAll);
  } else {
    initAll();
  }
})();
