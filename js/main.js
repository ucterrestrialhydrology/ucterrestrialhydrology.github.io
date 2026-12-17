// Mobile menu, expandable research cards, and photo lightbox.
document.addEventListener("DOMContentLoaded", function () {
  // Mark images that are not in images/ yet so CSS can hide the broken icon.
  document.querySelectorAll("img").forEach(function (im) {
    function miss() { im.classList.add("missing"); }
    if (im.complete && im.naturalWidth === 0) miss(); else im.addEventListener("error", miss);
  });

  var toggle = document.querySelector(".nav-toggle");
  var nav = document.querySelector(".nav");
  if (toggle && nav) {
    toggle.addEventListener("click", function () {
      var open = nav.classList.toggle("open");
      toggle.setAttribute("aria-expanded", open ? "true" : "false");
    });
  }

  // Home page research cards: click opens an expanded view (picture + text),
  // like the original Wix gallery, with previous/next arrows and a close button.
  var cards = Array.prototype.slice.call(document.querySelectorAll(".area"));
  if (cards.length) {
    var ex = document.createElement("div");
    ex.className = "expand";
    ex.setAttribute("role", "dialog");
    ex.setAttribute("aria-modal", "true");
    ex.innerHTML =
      '<button class="ex-close" aria-label="Close">&times;</button>' +
      '<button class="ex-prev" aria-label="Previous">&#8249;</button>' +
      '<div class="ex-body"><div class="ex-media"><img alt=""></div>' +
      '<div class="ex-text"><h2></h2><div class="ex-desc"></div></div></div>' +
      '<button class="ex-next" aria-label="Next">&#8250;</button>';
    document.body.appendChild(ex);
    var exImg = ex.querySelector("img"), exTitle = ex.querySelector("h2"), exDesc = ex.querySelector(".ex-desc");
    var cur = 0, lastFocus = null;
    function openCard(i) {
      cur = (i + cards.length) % cards.length;
      var c = cards[cur], text = c.querySelector(".area-text").cloneNode(true);
      var h = text.querySelector("h3");
      exTitle.textContent = h ? h.textContent : "";
      if (h) h.remove();
      exDesc.innerHTML = text.innerHTML;
      exImg.src = c.querySelector("img").src;
      exImg.alt = exTitle.textContent;
      if (!ex.classList.contains("open")) lastFocus = document.activeElement;
      ex.classList.add("open");
      document.body.style.overflow = "hidden";
      ex.querySelector(".ex-close").focus();
    }
    function closeCard() {
      ex.classList.remove("open");
      document.body.style.overflow = "";
      if (lastFocus) lastFocus.focus();
    }
    cards.forEach(function (c, i) {
      c.setAttribute("role", "button");
      c.addEventListener("click", function () { openCard(i); });
      c.addEventListener("keydown", function (e) {
        if (e.key === "Enter" || e.key === " ") { e.preventDefault(); openCard(i); }
      });
    });
    ex.querySelector(".ex-close").addEventListener("click", closeCard);
    ex.querySelector(".ex-prev").addEventListener("click", function () { openCard(cur - 1); });
    ex.querySelector(".ex-next").addEventListener("click", function () { openCard(cur + 1); });
    document.addEventListener("keydown", function (e) {
      if (!ex.classList.contains("open")) return;
      if (e.key === "Escape") closeCard();
      if (e.key === "ArrowLeft") openCard(cur - 1);
      if (e.key === "ArrowRight") openCard(cur + 1);
    });
  }

  // News page: filter items by category, hiding months left empty.
  var filterBtns = document.querySelectorAll(".news-filter button");
  filterBtns.forEach(function (btn) {
    btn.addEventListener("click", function () {
      var f = btn.getAttribute("data-filter");
      filterBtns.forEach(function (b) { b.classList.toggle("active", b === btn); });
      document.querySelectorAll(".news li[data-cat]").forEach(function (li) {
        li.classList.toggle("hidden", f !== "all" && li.getAttribute("data-cat") !== f);
      });
      document.querySelectorAll(".news ul").forEach(function (ul) {
        var empty = !ul.querySelector("li:not(.hidden)");
        ul.classList.toggle("hidden", empty);
        var h = ul.previousElementSibling;
        if (h && h.classList.contains("news-month")) h.classList.toggle("hidden", empty);
      });
    });
  });

  // Footer year
  document.querySelectorAll(".year-now").forEach(function (el) {
    el.textContent = new Date().getFullYear();
  });

  // Lightbox for the photo gallery and the Projects/Data figures
  var links = Array.prototype.slice.call(document.querySelectorAll(".gallery a, a.zoom"));
  if (!links.length) return;
  var box = document.createElement("div");
  box.className = "lightbox";
  box.innerHTML =
    '<button class="lb-close" aria-label="Close">&times;</button>' +
    '<button class="lb-prev" aria-label="Previous">&#8249;</button>' +
    '<img alt="">' +
    '<button class="lb-next" aria-label="Next">&#8250;</button>';
  document.body.appendChild(box);
  var img = box.querySelector("img");
  var idx = 0;
  function show(i) {
    idx = (i + links.length) % links.length;
    img.src = links[idx].getAttribute("href");
    img.alt = links[idx].querySelector("img").alt;
    box.classList.add("open");
  }
  function close() { box.classList.remove("open"); }
  links.forEach(function (a, i) {
    a.addEventListener("click", function (e) { e.preventDefault(); show(i); });
  });
  box.querySelector(".lb-close").addEventListener("click", close);
  box.querySelector(".lb-prev").addEventListener("click", function (e) { e.stopPropagation(); show(idx - 1); });
  box.querySelector(".lb-next").addEventListener("click", function (e) { e.stopPropagation(); show(idx + 1); });
  box.addEventListener("click", function (e) { if (e.target === box) close(); });
  document.addEventListener("keydown", function (e) {
    if (!box.classList.contains("open")) return;
    if (e.key === "Escape") close();
    if (e.key === "ArrowLeft") show(idx - 1);
    if (e.key === "ArrowRight") show(idx + 1);
  });
});
