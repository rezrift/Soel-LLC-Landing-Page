# soel.gg

Static website for Soel LLC. No frameworks, no Node.

## Managing games (the dashboard)

Go to **soel.gg/admin** and sign in with GitHub. Under **Games → Game list** you can:

- **Add a game**: click *Add Game*, fill in the name, web address, Roblox link and images.
- **Hide a game**: turn off *Show on website*. Its card, page and footer link disappear (nothing is deleted).
- **Reorder**: drag games in the list. That's the order on the site.
- **Switches per game**: *Use as home page banner*, *Feature on home page*, *Show 'New' badge*, *Show live player and visit counts*.

Saving commits to GitHub. The **Build and deploy site** workflow then rebuilds and publishes the site (about 1–2 minutes).

Everything for games lives in `site/data/games.json`. You can also edit that file by hand.

### One-time setup

1. Push this folder to your GitHub repo (replace the old site files).
2. In `site/admin/config.yml`, set `repo:` to your repo (e.g. `owner/repo-name`).
3. In GitHub: **Settings → Pages → Source → GitHub Actions**. Keep the custom domain set to `soel.gg`.
4. Live numbers are handled by `.github/workflows/stats.yml` ("Update stats"), which runs every 15 minutes, fetches every game that has a Roblox place ID, and commits `site/data/stats.json`. Delete your old stats workflow so the two don't fight over the file.
5. To sign in to the dashboard: open soel.gg/admin and choose **Sign In Using Access Token**. Create a fine-grained GitHub token with *Contents: Read and write* access to this repo only.

## Folders

- `site/` — the finished website. CSS, JS, images, data and the dashboard live here.
- `site/data/games.json` — the game list
- `site/admin/` — the dashboard (Sveltia CMS)
- `src/layout.html` — shared head, header and footer
- `src/pages/` — hand-written pages (home, studio, news, careers, press, contact, legal)
- `build.ps1` — builds `src/` + `games.json` into `site/`. Game pages are generated, so don't edit `site/games/` by hand.

## Editing other pages locally

1. Edit a file in `src/pages/` (or `src/layout.html`).
2. Run `powershell -ExecutionPolicy Bypass -File build.ps1`
3. Commit and push. The workflow deploys it.

Styles are in `site/css/style.css` and the script is `site/js/main.js` (edit directly, no build needed).

## Live numbers

`site/js/main.js` reads `site/data/games.json` and `site/data/stats.json`. `scripts/update-stats.ps1` writes `stats.json` (run it locally the same way as the build). Anything missing shows as "—". Numbers are never made up. Lifetime visits count every live game, including hidden ones.

"Peak players" shows the higher of the game's *All-time peak players* (set in the dashboard, e.g. 1600 for Midnight Hours) and the peak the stats workflow has seen.

## Previewing locally

```
powershell -ExecutionPolicy Bypass -File scripts/serve.ps1 -Root site -Port 4321
```

Then open http://localhost:4321.
