(function () {
  "use strict";

  if (window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
    document.querySelectorAll(".kole-reveal").forEach(function (el) {
      el.classList.add("is-visible");
    });
    return;
  }

  function markReveals() {
    var selectors = [
      ".home-section",
      ".culture-section",
      ".mag-section",
      ".product-grid > .product-card",
      ".cat-tiles > .cat-tile",
      ".univers-kole__grid > .univers-card",
      ".trust-strip__grid > .trust-item",
      ".mag-grid > .mag-card",
      ".mag-contents",
      ".mag-impact-block",
      ".vendor-strip > .vendor-chip",
      ".section-header",
      ".filters",
      ".page-title",
      ".jumia-cart",
      ".product-detail",
    ];

    selectors.forEach(function (sel) {
      document.querySelectorAll(sel).forEach(function (el, index) {
        if (el.classList.contains("kole-reveal")) return;
        el.classList.add("kole-reveal");
        if (index % 4 === 1) el.classList.add("kole-reveal-delay-1");
        else if (index % 4 === 2) el.classList.add("kole-reveal-delay-2");
        else if (index % 4 === 3) el.classList.add("kole-reveal-delay-3");
      });
    });
  }

  function observe() {
    var nodes = document.querySelectorAll(".kole-reveal");
    if (!nodes.length) return;

    if (!("IntersectionObserver" in window)) {
      nodes.forEach(function (el) {
        el.classList.add("is-visible");
      });
      return;
    }

    var io = new IntersectionObserver(
      function (entries) {
        entries.forEach(function (entry) {
          if (!entry.isIntersecting) return;
          entry.target.classList.add("is-visible");
          io.unobserve(entry.target);
        });
      },
      { rootMargin: "0px 0px -8% 0px", threshold: 0.12 }
    );

    nodes.forEach(function (el) {
      io.observe(el);
    });
  }

  function init() {
    markReveals();
    observe();
  }

  if (document.readyState === "loading") {
    document.addEventListener("DOMContentLoaded", init);
  } else {
    init();
  }
})();
