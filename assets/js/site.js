(() => {
  "use strict";

  const header = document.querySelector("[data-header]");
  if (header) {
    const updateHeader = () => {
      header.classList.toggle("is-scrolled", window.scrollY > 8);
    };
    updateHeader();
    window.addEventListener("scroll", updateHeader, { passive: true });
  }

  const navToggle = document.querySelector("[data-nav-toggle]");
  const nav = document.querySelector("[data-nav]");
  if (navToggle && nav) {
    const setNav = (open) => {
      navToggle.setAttribute("aria-expanded", String(open));
      nav.classList.toggle("is-open", open);
      const label = navToggle.querySelector(".nav-toggle__label");
      if (label) label.textContent = open ? (navToggle.dataset.labelClose || "Close") : (navToggle.dataset.labelOpen || "Menu");
    };

    navToggle.addEventListener("click", () => {
      setNav(navToggle.getAttribute("aria-expanded") !== "true");
    });

    nav.addEventListener("click", (event) => {
      if (event.target.closest("a")) setNav(false);
    });

    document.addEventListener("keydown", (event) => {
      if (event.key === "Escape" && navToggle.getAttribute("aria-expanded") === "true") {
        setNav(false);
        navToggle.focus();
      }
    });

    window.addEventListener("resize", () => {
      if (window.innerWidth > 860) setNav(false);
    });
  }

  const parallaxLayers = Array.from(document.querySelectorAll("[data-parallax-layer]"));
  if (parallaxLayers.length) {
    const motionQuery = window.matchMedia("(prefers-reduced-motion: reduce)");
    let motionEnabled = !motionQuery.matches;
    let frame = null;

    const updateParallax = () => {
      frame = null;
      if (!motionEnabled) return;

      const viewport = window.innerHeight;
      parallaxLayers.forEach((layer) => {
        const host = layer.closest("[data-parallax]");
        if (!host) return;

        const rect = host.getBoundingClientRect();
        if (rect.bottom < -200 || rect.top > viewport + 200) return;

        const progress = (rect.top + rect.height / 2 - viewport / 2) / viewport;
        const depth = parseFloat(layer.dataset.parallaxDepth || "0.08");
        const max = parseFloat(layer.dataset.parallaxMax || "20");
        const shift = Math.max(-max, Math.min(max, progress * depth * 200));
        layer.style.transform = `translate3d(0, ${shift.toFixed(2)}px, 0)`;
      });
    };

    const queueParallax = () => {
      if (frame === null) frame = window.requestAnimationFrame(updateParallax);
    };

    const handleMotionChange = (event) => {
      motionEnabled = !event.matches;
      if (!motionEnabled) {
        parallaxLayers.forEach((layer) => {
          layer.style.transform = "";
        });
      } else {
        queueParallax();
      }
    };

    window.addEventListener("scroll", queueParallax, { passive: true });
    window.addEventListener("resize", queueParallax);
    motionQuery.addEventListener?.("change", handleMotionChange);
    queueParallax();
  }

  const filterRoot = document.querySelector("[data-event-filters]");
  const sections = Array.from(document.querySelectorAll("[data-events-section]"));
  if (!filterRoot || sections.length === 0) return;

  const searchInput = filterRoot.querySelector("[data-event-search]");
  const formatSelect = filterRoot.querySelector("[data-filter-format]");
  const countOutput = filterRoot.querySelector("[data-filter-count]");
  const categoryButtons = Array.from(filterRoot.querySelectorAll("[data-filter-category]"));
  const resetButtons = Array.from(document.querySelectorAll("[data-filter-reset], [data-filter-reset-inline]"));
  const tabs = Array.from(document.querySelectorAll("[data-view-tab]"));
  const cards = Array.from(document.querySelectorAll("[data-event-card]"));

  const noMatchText = filterRoot.dataset.noMatch || "No events match";
  const showingOne = filterRoot.dataset.showingOne || "Showing {count} event";
  const showingOther = filterRoot.dataset.showingOther || "Showing {count} events";

  const state = {
    query: "",
    category: "all",
    format: "all",
  };

  const normalize = (value) => (value || "").toLowerCase().replace(/\s+/g, " ").trim();

  const matches = (card) => {
    if (state.category !== "all" && card.dataset.category !== state.category) return false;
    if (state.format !== "all" && card.dataset.format !== state.format) return false;
    if (!state.query) return true;

    const haystack = normalize(
      [card.dataset.title, card.dataset.speakers, card.dataset.venue].join(" ")
    );
    return haystack.includes(state.query);
  };

  const applyFilters = () => {
    cards.forEach((card) => {
      card.hidden = !matches(card);
    });

    sections.forEach((section) => {
      const grid = section.querySelector("[data-event-grid]");
      if (!grid) return;
      const empty = section.querySelector("[data-filter-empty]");
      if (!empty) return;
      const hasVisibleCard = Array.from(grid.querySelectorAll("[data-event-card]")).some(
        (card) => !card.hidden
      );
      empty.hidden = hasVisibleCard;
    });

    const activeSection = sections.find((section) => section.classList.contains("is-active"));
    const visible = activeSection
      ? Array.from(activeSection.querySelectorAll("[data-event-card]")).filter((card) => !card.hidden).length
      : cards.filter((card) => !card.hidden).length;

    if (countOutput) {
      const template = visible === 1 ? showingOne : showingOther;
      countOutput.textContent = visible === 0 ? noMatchText : template.replace("{count}", String(visible));
    }
  };

  const setCategory = (value) => {
    state.category = value;
    categoryButtons.forEach((button) => {
      const active = button.dataset.filterCategory === value;
      button.classList.toggle("is-active", active);
      button.setAttribute("aria-pressed", String(active));
    });
  };

  const reset = () => {
    state.query = "";
    state.format = "all";
    if (searchInput) searchInput.value = "";
    if (formatSelect) formatSelect.value = "all";
    setCategory("all");
    applyFilters();
  };

  let searchTimer;
  searchInput?.addEventListener("input", () => {
    window.clearTimeout(searchTimer);
    searchTimer = window.setTimeout(() => {
      state.query = normalize(searchInput.value);
      applyFilters();
    }, 120);
  });

  formatSelect?.addEventListener("change", () => {
    state.format = formatSelect.value;
    applyFilters();
  });

  categoryButtons.forEach((button) => {
    button.addEventListener("click", () => {
      setCategory(button.dataset.filterCategory);
      applyFilters();
    });
  });

  resetButtons.forEach((button) => {
    button.addEventListener("click", reset);
  });

  const selectView = (view, focus = false) => {
    tabs.forEach((tab) => {
      const active = tab.dataset.viewTab === view;
      tab.setAttribute("aria-selected", String(active));
      tab.tabIndex = active ? 0 : -1;
      if (active && focus) tab.focus();
    });

    sections.forEach((section) => {
      section.classList.toggle("is-active", section.dataset.eventsSection === view);
    });

    applyFilters();
  };

  tabs.forEach((tab, index) => {
    tab.tabIndex = tab.getAttribute("aria-selected") === "true" ? 0 : -1;

    tab.addEventListener("click", () => selectView(tab.dataset.viewTab));

    tab.addEventListener("keydown", (event) => {
      if (event.key !== "ArrowRight" && event.key !== "ArrowLeft") return;
      event.preventDefault();
      const direction = event.key === "ArrowRight" ? 1 : -1;
      const next = tabs[(index + direction + tabs.length) % tabs.length];
      selectView(next.dataset.viewTab, true);
    });
  });

  applyFilters();
})();
