// Soel site script.
// - Mobile nav toggle, header border on scroll, reveal-on-scroll
// - Live numbers from /data/games.json (static) + /data/stats.json (written by
//   the GitHub Action that polls Roblox). Never invents numbers: anything
//   missing stays as "—".
//
// Markup hooks:
//   data-stat="visits|playing|games-live|in-dev"      studio totals
//   data-game="<slug>" data-field="playing|visits|peakPlaying"   one game
//   data-updated                                       "updated 5m ago"
//   data-year                                          current year

document.documentElement.classList.add("js");

const reduceMotion = window.matchMedia("(prefers-reduced-motion: reduce)").matches;

function formatNumber(n) {
  if (typeof n !== "number" || !Number.isFinite(n)) return "—";
  if (n >= 1e9) return (n / 1e9).toFixed(1).replace(/\.0$/, "") + "B";
  if (n >= 1e6) return (n / 1e6).toFixed(1).replace(/\.0$/, "") + "M";
  if (n >= 1e4) return (n / 1e3).toFixed(1).replace(/\.0$/, "") + "K";
  return n.toLocaleString("en-US");
}

function timeAgo(iso) {
  if (!iso) return "";
  const mins = Math.round((Date.now() - new Date(iso).getTime()) / 60000);
  if (mins < 1) return "Updated just now";
  if (mins < 60) return `Updated ${mins}m ago`;
  const hours = Math.round(mins / 60);
  if (hours < 24) return `Updated ${hours}h ago`;
  return `Updated ${Math.round(hours / 24)}d ago`;
}

// Count up from 0 to the target, keeping the same formatting at the end.
function setNumber(el, value) {
  if (typeof value !== "number" || !Number.isFinite(value)) {
    el.textContent = "—";
    return;
  }
  const finalText = formatNumber(value);
  if (reduceMotion || value === 0) {
    el.textContent = finalText;
    return;
  }
  const start = performance.now();
  const dur = 1400;
  const tick = (now) => {
    const t = Math.min(1, (now - start) / dur);
    const eased = 1 - Math.pow(1 - t, 3);
    el.textContent = t < 1 ? formatNumber(Math.round(value * eased)) : finalText;
    if (t < 1) requestAnimationFrame(tick);
  };
  requestAnimationFrame(tick);
}

// Only animate once the number is on screen.
const numberQueue = new Map();
const numberObserver =
  "IntersectionObserver" in window
    ? new IntersectionObserver(
        (entries) => {
          for (const e of entries) {
            if (!e.isIntersecting) continue;
            numberObserver.unobserve(e.target);
            setNumber(e.target, numberQueue.get(e.target));
          }
        },
        { threshold: 0.4 }
      )
    : null;

function queueNumber(el, value) {
  if (!numberObserver) return setNumber(el, value);
  numberQueue.set(el, value);
  numberObserver.observe(el);
}

async function loadStats() {
  const statEls = document.querySelectorAll("[data-stat], [data-game][data-field], [data-updated]");
  if (!statEls.length) return;

  const [{ games }, stats] = await Promise.all([
    fetch("/data/games.json").then((r) => r.json()),
    fetch("/data/stats.json", { cache: "no-store" }).then((r) => r.json()),
  ]);

  // Studio totals count every live game (hidden ones still count toward lifetime
  // visits); the "games live" / "in development" counts only include visible ones.
  const live = games.filter((g) => g.status === "live");
  const shown = games.filter((g) => g.visible !== false);
  const liveStats = live.map((g) => stats.games?.[g.slug]).filter(Boolean);
  const sum = (key) =>
    liveStats.some((s) => typeof s[key] === "number")
      ? liveStats.reduce((a, s) => a + (typeof s[key] === "number" ? s[key] : 0), 0)
      : null;

  const totals = {
    visits: sum("visits"),
    playing: sum("playing"),
    "games-live": shown.filter((g) => g.status === "live").length,
    "in-dev": shown.filter((g) => g.status !== "live").length,
  };

  document.querySelectorAll("[data-stat]").forEach((el) => queueNumber(el, totals[el.dataset.stat]));
  document.querySelectorAll("[data-game][data-field]").forEach((el) => {
    let value = stats.games?.[el.dataset.game]?.[el.dataset.field];
    // Peak players: use the all-time peak from games.json (entered in the dashboard)
    // when it's higher than the peak the stats workflow has seen since it started.
    if (el.dataset.field === "peakPlaying") {
      const allTime = games.find((g) => g.slug === el.dataset.game)?.peakPlayers;
      if (typeof allTime === "number") value = Math.max(allTime, typeof value === "number" ? value : 0);
    }
    const row = el.closest("[data-hide-empty]");
    if (row && (typeof value !== "number" || value === 0)) {
      row.remove();
      return;
    }
    queueNumber(el, value);
  });
  document.querySelectorAll("[data-updated]").forEach((el) => {
    el.textContent = timeAgo(stats.generatedAt);
  });
}

function initNav() {
  const header = document.querySelector(".site-header");
  const toggle = document.querySelector(".nav-toggle");
  const nav = document.getElementById("site-nav");

  if (toggle && nav) {
    const setOpen = (open) => {
      nav.classList.toggle("open", open);
      document.body.classList.toggle("menu-open", open);
      toggle.setAttribute("aria-expanded", String(open));
      toggle.setAttribute("aria-label", open ? "Close menu" : "Open menu");
    };
    toggle.addEventListener("click", () => {
      // Disclosure pattern: focus stays on the button; Tab moves into the menu next.
      setOpen(!nav.classList.contains("open"));
    });
    nav.addEventListener("click", (e) => {
      if (e.target.closest("a")) setOpen(false);
    });
    // Close on Escape or a tap outside the menu.
    document.addEventListener("keydown", (e) => {
      if (e.key === "Escape" && nav.classList.contains("open")) {
        setOpen(false);
        toggle.focus();
      }
    });
    document.addEventListener("click", (e) => {
      if (nav.classList.contains("open") && !nav.contains(e.target) && !toggle.contains(e.target)) setOpen(false);
    });
    // If the window grows past the mobile breakpoint, reset the menu.
    window.matchMedia("(min-width: 881px)").addEventListener("change", (e) => {
      if (e.matches) setOpen(false);
    });
  }

  // On the home page, underline "Games" while the Games section is on screen.
  const gamesLink = document.querySelector('.nav a[href="/#games"]');
  const gamesSection = document.getElementById("games");
  if (gamesLink && gamesSection && "IntersectionObserver" in window) {
    new IntersectionObserver(
      ([entry]) => {
        if (entry.isIntersecting) gamesLink.setAttribute("aria-current", "location");
        else if (gamesLink.getAttribute("aria-current") === "location") gamesLink.removeAttribute("aria-current");
      },
      { rootMargin: "-35% 0px -55% 0px" }
    ).observe(gamesSection);
  }

  if (header) {
    const onScroll = () => header.classList.toggle("scrolled", window.scrollY > 8);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
  }
}

function initReveal() {
  const els = document.querySelectorAll(".reveal");
  if (!("IntersectionObserver" in window) || reduceMotion) {
    els.forEach((el) => el.classList.add("in"));
    return;
  }
  const io = new IntersectionObserver(
    (entries) => {
      for (const e of entries) {
        if (e.isIntersecting) {
          e.target.classList.add("in");
          io.unobserve(e.target);
        }
      }
    },
    { rootMargin: "0px 0px 10% 0px", threshold: 0 }
  );
  els.forEach((el) => io.observe(el));
}

document.querySelectorAll("[data-year]").forEach((el) => (el.textContent = new Date().getFullYear()));
initNav();
initReveal();
loadStats().catch((err) => console.error("Failed to load stats:", err));
