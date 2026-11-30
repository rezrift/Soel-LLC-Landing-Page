# Builds the static site into site/.
#
#   site/data/games.json     the game list (edit it in the dashboard at /admin)
#   src/layout.html          shared <head>, header and footer
#   src/pages/**.html        hand-written pages, each starting with a settings block:
#                              <!--
#                              title: Page title
#                              description: One sentence for search results
#                              nav: games            (which nav link is highlighted)
#                              og_image: /assets/... (optional share image)
#                              -->
#
# Game pages (site/games/<slug>/) are generated from games.json. Games with
# "visible": false get no page, no card and no footer link.
#
# Tokens you can use in src/ files:
#   {{icon:name}}            an icon from the list below
#   {{games:hero}}           home page hero (game with "hero": true)
#   {{games:featured}}       featured game section ("featured": true)
#   {{games:cards}}          card grid of all visible games
#   {{games:teaser}}         teaser for the first visible in-development game
#   {{games:footer}}         footer links
#   {{games:names}} / {{games:indev_names}} / {{games:press_art}}   press kit
#
# Run:  powershell -ExecutionPolicy Bypass -File build.ps1

$ErrorActionPreference = "Stop"
$root  = $PSScriptRoot
$src   = Join-Path $root "src"
$out   = Join-Path $root "site"
$utf8  = New-Object System.Text.UTF8Encoding($false)

$icons = @{
  logo    = '<svg viewBox="0 104 984 772" aria-hidden="true"><path fill="#F00012" d="M0 110 492 352 984 110V872H0Z"/><path fill="#161616" d="M234 443H750a152 152 0 0 1 0 304H712C660 747 612 665 492 665S324 747 272 747H234a152 152 0 0 1 0-304Z"/><circle cx="247" cy="590" r="73" fill="#FEFDFD"/><circle cx="737" cy="590" r="73" fill="#FEFDFD"/></svg>'
  roblox  = '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M18.926 23.998 0 18.892 5.075.002 24 5.108ZM15.348 10.09l-5.282-1.453-1.414 5.273 5.282 1.453z"/></svg>'
  x       = '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M18.901 1.153h3.68l-8.04 9.19L24 22.846h-7.406l-5.8-7.584-6.638 7.584H.474l8.6-9.83L0 1.154h7.594l5.243 6.932ZM17.61 20.644h2.039L6.486 3.24H4.298Z"/></svg>'
  tiktok  = '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M12.525.02c1.31-.02 2.61-.01 3.91-.02.08 1.53.63 3.09 1.75 4.17 1.12 1.11 2.7 1.62 4.24 1.79v4.03c-1.44-.05-2.89-.35-4.2-.97-.57-.26-1.1-.59-1.62-.93-.01 2.92.01 5.84-.02 8.75-.08 1.4-.54 2.79-1.35 3.94-1.31 1.92-3.58 3.17-5.91 3.21-1.43.08-2.86-.31-4.08-1.03-2.02-1.19-3.44-3.37-3.65-5.71-.02-.5-.03-1-.01-1.49.18-1.9 1.12-3.72 2.58-4.96 1.66-1.44 3.98-2.13 6.15-1.72.02 1.48-.04 2.96-.04 4.44-.99-.32-2.15-.23-3.02.37-.63.41-1.11 1.04-1.36 1.75-.21.51-.15 1.07-.14 1.61.24 1.64 1.82 3.02 3.5 2.87 1.12-.01 2.19-.66 2.77-1.61.19-.33.4-.67.41-1.06.1-1.79.06-3.57.07-5.36.01-4.03-.01-8.05.02-12.07z"/></svg>'
  twitch  = '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M11.571 4.714h1.715v5.143H11.57zm4.715 0H18v5.143h-1.714zM6 0 1.714 4.286v15.428h5.143V24l4.286-4.286h3.428L22.286 12V0zm14.571 11.143-3.428 3.428h-3.429l-3 3v-3H6.857V1.714h13.714z"/></svg>'
  youtube = '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M23.498 6.186a3.016 3.016 0 0 0-2.122-2.136C19.505 3.545 12 3.545 12 3.545s-7.505 0-9.377.505A3.017 3.017 0 0 0 .502 6.186C0 8.07 0 12 0 12s0 3.93.502 5.814a3.016 3.016 0 0 0 2.122 2.136c1.871.505 9.376.505 9.376.505s7.505 0 9.377-.505a3.015 3.015 0 0 0 2.122-2.136C24 15.93 24 12 24 12s0-3.93-.502-5.814zM9.545 15.568V8.432L15.818 12l-6.273 3.568z"/></svg>'
  mail    = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="2" y="4" width="20" height="16" rx="3"/><path d="m3 7 9 6 9-6"/></svg>'
  arrow   = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6"/></svg>'
  play    = '<svg viewBox="0 0 24 24" fill="currentColor" aria-hidden="true"><path d="M7 4.5v15a1 1 0 0 0 1.52.85l12-7.5a1 1 0 0 0 0-1.7l-12-7.5A1 1 0 0 0 7 4.5Z"/></svg>'
  download= '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 4v11M7 10l5 5 5-5M5 20h14"/></svg>'
  users   = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="9" cy="8" r="3.5"/><path d="M2.5 20a6.5 6.5 0 0 1 13 0M16 4.5a3.5 3.5 0 0 1 0 7M18 14.5a6.5 6.5 0 0 1 3.5 5.5"/></svg>'
  food    = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 7c-1.5-2-5-2.5-6.5 0S4 14 6 18s4.5 3 6 2c1.5 1 4 2 6-2s2-8.5.5-11S13.5 5 12 7Z"/><path d="M12 7c0-2 1-3.5 3-4"/></svg>'
  moon    = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M20 14.5A8 8 0 1 1 9.5 4a6.5 6.5 0 0 0 10.5 10.5Z"/></svg>'
  alert   = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3 2 20h20Z"/><path d="M12 10v4M12 17.5v.01"/></svg>'
  window  = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="2"/><path d="M3 12h18M12 3v18"/></svg>'
  phone   = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="6" y="2" width="12" height="20" rx="2.5"/><path d="M11 18h2"/></svg>'
  eye     = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M2 12s3.5-7 10-7 10 7 10 7-3.5 7-10 7S2 12 2 12Z"/><circle cx="12" cy="12" r="3"/></svg>'
  hand    = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 13V5.5a1.5 1.5 0 0 1 3 0V12M11 11.5V4a1.5 1.5 0 0 1 3 0v7.5M14 11.5V6a1.5 1.5 0 0 1 3 0v8a7 7 0 0 1-7 7h-.5a6 6 0 0 1-4.6-2.2L3 16.5a1.5 1.5 0 0 1 2.2-2l2.8 2"/></svg>'
  blocks  = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><rect x="3" y="4" width="4" height="16" rx="1"/><rect x="10" y="4" width="4" height="16" rx="1" transform="rotate(12 12 12)"/><rect x="17" y="6" width="4" height="16" rx="1" transform="rotate(28 19 14)"/></svg>'
  sound   = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M11 5 6 9H3v6h3l5 4Z"/><path d="M15.5 8.5a5 5 0 0 1 0 7M18.5 5.5a9 9 0 0 1 0 13"/></svg>'
  sparkle = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M12 3v4M12 17v4M3 12h4M17 12h4M6 6l2.5 2.5M15.5 15.5 18 18M6 18l2.5-2.5M15.5 8.5 18 6"/></svg>'
  sword   = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M14.5 17.5 3 6V3h3l11.5 11.5M13 19l6-6M16 16l4 4M19 21l2-2"/></svg>'
  trophy  = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0ZM17 6h3v2a3 3 0 0 1-3 3M7 6H4v2a3 3 0 0 0 3 3"/></svg>'
  map     = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="m3 6 6-3 6 3 6-3v15l-6 3-6-3-6 3Z"/><path d="M9 3v15M15 6v15"/></svg>'
  clock   = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><circle cx="12" cy="12" r="9"/><path d="M12 7v5l3 2"/></svg>'
  mystery = '<svg viewBox="0 0 220 110" aria-hidden="true"><rect x="20" y="25" width="180" height="60" rx="30" fill="#161616" stroke="#e0263f" stroke-width="3"/><circle cx="72" cy="55" r="13" fill="#FEFDFD"/><circle cx="148" cy="55" r="13" fill="#FEFDFD"/></svg>'
}

# ---------- helpers ----------

function E($s) { if ($null -eq $s) { return "" }; return [System.Net.WebUtility]::HtmlEncode([string]$s) }

# Encodes text, then turns [label](/path or https://... or mailto:...) into links.
function Format-Text($s) {
  $h = E $s
  return [regex]::Replace($h, '\[([^\]]+)\]\(((?:/|https?://|mailto:)[^)\s]+)\)', {
    param($m)
    $u = $m.Groups[2].Value
    $ext = ""
    if ($u -match '^https?://') { $ext = ' target="_blank" rel="noopener"' }
    return "<a href=""$u""$ext>$($m.Groups[1].Value)</a>"
  })
}

function Paras($s) {
  if (-not $s) { return "" }
  return (($s -split "\r?\n\s*\r?\n") | Where-Object { $_.Trim() } | ForEach-Object { "<p>$(Format-Text $_.Trim())</p>" }) -join "`n"
}

function AccentAttr($g) {
  if ($g.accent -match '^#[0-9a-fA-F]{3,8}$') { return " style=""--accent: $($g.accent)""" }
  return ""
}

function Icon($name) { if ($name -and $icons.ContainsKey($name)) { return $icons[$name] }; return $icons["sparkle"] }

function IsLive($g) { return $g.status -eq "live" }

function Badges($g) {
  $b = @()
  if ($g.isNew) { $b += '<span class="badge badge-new">New</span>' }
  if (IsLive $g) { $b += '<span class="badge badge-live"><span class="dot dot-pulse"></span>Live</span>' }
  else { $b += '<span class="badge badge-dev">In development</span>' }
  return $b -join ""
}

# Art for in-development games: their image as a cutout (a transparent PNG works best),
# or a mystery placeholder if there's no image yet.
function TeaserArt($g) {
  if ($g.image) { return "<img src=""$(E $g.image)"" alt=""$(E $g.imageAlt)"" loading=""lazy"">" }
  return $icons["mystery"]
}

function PlaceholderArt($g) {
  return "<div class=""shoes-art"">$(TeaserArt $g)<span class=""q"">CLASSIFIED</span></div>"
}

function StatBlock($g, $field, $label) {
  return "<div><div class=""g-value"" data-game=""$(E $g.slug)"" data-field=""$field"">&mdash;</div><div class=""g-label"">$label</div></div>"
}

function Card($g) {
  $media = PlaceholderArt $g
  if ($g.image -and (IsLive $g)) { $media = "<img src=""$(E $g.image)"" alt=""$(E $g.imageAlt)"" loading=""lazy"">" }
  if ((IsLive $g) -and $g.showStats) { $foot = (StatBlock $g "playing" "Playing") + (StatBlock $g "visits" "Visits") }
  elseif (IsLive $g) { $foot = '<div><div class="g-value">Free</div><div class="g-label">On Roblox</div></div>' }
  else { $foot = '<div><div class="g-value">TBA</div><div class="g-label">Release</div></div>' }
  return @"
      <a class="game-card accented reveal" href="/games/$(E $g.slug)/"$(AccentAttr $g)>
        <div class="game-card-media">
          $media
          <div class="badge-stack">$(Badges $g)</div>
        </div>
        <div class="game-card-body">
          <div class="game-card-genre">$(E $g.genre)</div>
          <h3>$(E $g.name)</h3>
          <p>$(E $g.blurb)</p>
          <div class="game-card-foot">
            <div class="g">$foot</div>
            <span class="arrow">{{icon:arrow}}</span>
          </div>
        </div>
      </a>
"@
}

function PlayButton($g, $cls) {
  if (-not $g.robloxUrl) { return "" }
  return "<a class=""btn $cls"" href=""$(E $g.robloxUrl)"" target=""_blank"" rel=""noopener"">{{icon:play}} Play on Roblox</a>"
}

function HeroSection($g) {
  if (-not $g) { return "" }
  $pill = ""
  if ($g.isNew) { $pill = "<a class=""pill"" href=""/games/$(E $g.slug)/""><b>NEW</b> $(E $g.name) is out now {{icon:arrow}}</a>" }
  $play = ""
  if ($g.robloxUrl) { $play = "<a class=""btn btn-primary"" href=""$(E $g.robloxUrl)"" target=""_blank"" rel=""noopener"">{{icon:play}} Play $(E $g.name)</a>" }
  # Home banner: homeImage if set, otherwise the game page banner, otherwise the card image.
  $img = $g.homeImage; $pos = $g.homePosition
  if (-not $img) { $img = $g.heroImage; $pos = $g.heroPosition }
  if (-not $img) { $img = $g.image }
  if (-not $pos) { $pos = "center" }
  $art = ""
  if ($img) { $art = "<div class=""hero-art"" aria-hidden=""true""><img src=""$(E $img)"" alt="""" style=""object-position: $(E $pos)"" fetchpriority=""high""></div>" }
  return @"
<section class="hero">
  $art
  <div class="container">
    <div class="hero-content">
      $pill
      <h1 class="h-xl">Worlds people<br> <em>come back to.</em></h1>
      <p class="lead">Soel is an independent studio making Roblox games you'll want to play again and again.</p>
      <div class="btn-row">
        $play
        <a class="btn btn-ghost" href="/#games">See all games</a>
      </div>
    </div>

    <div class="hero-stats">
      <div class="stats" role="list">
        <div class="stat" role="listitem"><div class="stat-value" data-stat="visits">&mdash;</div><div class="stat-label">Lifetime visits</div></div>
        <div class="stat" role="listitem"><div class="stat-value"><span class="dot dot-pulse" aria-hidden="true"></span><span data-stat="playing">&mdash;</span></div><div class="stat-label">Playing right now</div></div>
        <div class="stat" role="listitem"><div class="stat-value" data-stat="games-live">&mdash;</div><div class="stat-label">Games live</div></div>
        <div class="stat" role="listitem"><div class="stat-value" data-stat="in-dev">&mdash;</div><div class="stat-label">In development</div></div>
      </div>
      <div class="stats-note" data-updated></div>
    </div>
  </div>
</section>
"@
}

function FeaturedSection($g) {
  if (-not $g) { return "" }
  $label = $g.featuredLabel; if (-not $label) { $label = "Featured game" }
  $stats = ""
  if ((IsLive $g) -and $g.showStats) {
    $stats = @"
        <div class="mini-stats">
          <div><div class="stat-value" data-game="$(E $g.slug)" data-field="visits">&mdash;</div><div class="stat-label">Visits</div></div>
          <div><div class="stat-value" data-game="$(E $g.slug)" data-field="playing">&mdash;</div><div class="stat-label">Playing now</div></div>
          <div data-hide-empty><div class="stat-value" data-game="$(E $g.slug)" data-field="peakPlaying">&mdash;</div><div class="stat-label">Peak players</div></div>
        </div>
"@
  }
  $play = ""
  if ($g.robloxUrl) { $play = "<a class=""btn btn-accent"" href=""$(E $g.robloxUrl)"" target=""_blank"" rel=""noopener"">{{icon:play}} Play now</a>" }
  $media = PlaceholderArt $g
  if ($g.image) { $media = "<img src=""$(E $g.image)"" alt=""$(E $g.imageAlt)"" loading=""lazy"">" }
  return @"
<section class="section accented" aria-labelledby="featured-title"$(AccentAttr $g)>
  <div class="container">
    <div class="feature">
      <a class="feature-media reveal" href="/games/$(E $g.slug)/" aria-label="$(E $g.name) game page">$media</a>
      <div class="feature-body reveal">
        <span class="eyebrow">$(E $label)</span>
        <h2 class="h-lg" id="featured-title">$(E $g.name)</h2>
        <ul class="tags"><li>$(E $g.genre)</li><li>Roblox</li></ul>
        <p class="lead">$(E $g.blurb)</p>
$stats
        <div class="btn-row">
          $play
          <a class="btn btn-ghost" href="/games/$(E $g.slug)/">Game page</a>
        </div>
      </div>
    </div>
  </div>
</section>
"@
}

function TeaserBlock($g, $headingTag) {
  return @"
    <div class="teaser reveal">
      <div>
        <span class="badge badge-dev">In development</span>
        <$headingTag class="teaser-word">$(E $g.name)</$headingTag>
        <p class="lead" style="margin-bottom:28px">$(E $g.tagline)</p>
        <div class="btn-row">
          <a class="btn btn-primary" href="https://www.roblox.com/communities/504512158/Soel-LLC#!/about" target="_blank" rel="noopener">{{icon:roblox}} Join the group to get notified</a>
          <a class="btn btn-ghost" href="https://www.tiktok.com/@soeldev" target="_blank" rel="noopener">{{icon:tiktok}} Follow the devlog</a>
        </div>
      </div>
      <div class="teaser-art">$(TeaserArt $g)</div>
    </div>
"@
}

function TeaserSection($g) {
  if (-not $g) { return "" }
  return "<section class=""section"" aria-label=""Coming soon"">`n  <div class=""container"">`n$(TeaserBlock $g 'h2')`n  </div>`n</section>"
}

function GamePage($g) {
  if (-not (IsLive $g)) {
    return @"
<section class="section">
  <div class="container">
$(TeaserBlock $g 'h1')
  </div>
</section>
<section class="section">
  <div class="container">
    <div class="section-head"><div>
      <span class="eyebrow">Follow along</span>
      <h2 class="h-lg" style="margin-top:14px">Watch it come together</h2>
      <p>Sneak peeks and devlogs go out on our socials first.</p>
    </div></div>
    <div class="socials">
      <a class="social" href="https://www.tiktok.com/@soeldev" target="_blank" rel="noopener">{{icon:tiktok}}<div><strong>TikTok</strong><span>@soeldev</span></div></a>
      <a class="social" href="https://www.youtube.com/@devsoel" target="_blank" rel="noopener">{{icon:youtube}}<div><strong>YouTube</strong><span>@devsoel</span></div></a>
      <a class="social" href="https://www.twitch.tv/soeldev" target="_blank" rel="noopener">{{icon:twitch}}<div><strong>Twitch</strong><span>soeldev</span></div></a>
      <a class="social" href="https://x.com/soeldev" target="_blank" rel="noopener">{{icon:x}}<div><strong>X</strong><span>@soeldev</span></div></a>
      <a class="social" href="https://www.roblox.com/communities/504512158/Soel-LLC#!/about" target="_blank" rel="noopener">{{icon:roblox}}<div><strong>Roblox</strong><span>Join the group</span></div></a>
    </div>
  </div>
</section>
"@
  }

  $heroImg = $g.heroImage; if (-not $heroImg) { $heroImg = $g.image }
  $heroArt = ""
  if ($heroImg) { $heroArt = "<div class=""game-hero-art"" aria-hidden=""true""><img src=""$(E $heroImg)"" alt="""" fetchpriority=""high"" style=""object-position: $(E $g.heroPosition)""></div>" }

  $sections = @()
  if ($g.about -or $g.warning) {
    $warn = ""
    if ($g.warning) { $warn = "<div class=""notice""><strong>Heads up:</strong> $(Format-Text $g.warning)</div>" }
    $sections += "<h2>About</h2>`n$(Paras $g.about)`n$warn"
  }
  if ($g.features -and $g.features.Count) {
    $title = $g.featuresTitle; if (-not $title) { $title = "Features" }
    $items = ($g.features | ForEach-Object { "<div class=""feature-item""><div class=""icon"">$(Icon $_.icon)</div><h3>$(E $_.title)</h3><p>$(E $_.text)</p></div>" }) -join "`n"
    $sections += "<h2>$(E $title)</h2>`n<div class=""features"">`n$items`n</div>"
  }
  if ($g.gallery -and $g.gallery.Count) {
    $i = 0
    $figs = ($g.gallery | ForEach-Object { $cls = ""; if ($i -eq 0) { $cls = ' class="wide"' }; $i++; "<figure$cls><img src=""$(E $_.image)"" alt=""$(E $_.alt)"" loading=""lazy""></figure>" }) -join "`n"
    $sections += "<h2>Gallery</h2>`n<div class=""gallery"">`n$figs`n</div>"
  }
  if ($g.updates -and $g.updates.Count) {
    $items = ($g.updates | ForEach-Object { "<li><span class=""date"">$(E $_.date)</span><strong>$(E $_.title)</strong><p>$(E $_.text)</p></li>" }) -join "`n"
    $sections += "<h2>Updates</h2>`n<ol class=""timeline"">`n$items`n</ol>"
  }
  $faqItems = @()
  if ($g.faq) { $faqItems += ($g.faq | ForEach-Object { "<details><summary>$(E $_.q)</summary><div>$(Format-Text $_.a)</div></details>" }) }
  $bugSubject = [Uri]::EscapeDataString("$($g.name) bug")
  $faqItems += "<details><summary>I found a bug. Where do I report it?</summary><div>Email <a href=""mailto:hello@soel.gg?subject=$bugSubject"">hello@soel.gg</a> with what happened and your Roblox username.</div></details>"
  $sections += "<h2>FAQ</h2>`n<div class=""faq"">`n$($faqItems -join "`n")`n</div>"

  $aside = @()
  if ($g.showStats) {
    $aside += @"
      <div class="panel">
        <h3>Live stats</h3>
        <dl class="kv">
          <div><dt>Playing now</dt><dd data-game="$(E $g.slug)" data-field="playing">&mdash;</dd></div>
          <div><dt>Total visits</dt><dd data-game="$(E $g.slug)" data-field="visits">&mdash;</dd></div>
          <div data-hide-empty><dt>Peak players</dt><dd data-game="$(E $g.slug)" data-field="peakPlaying">&mdash;</dd></div>
        </dl>
        <p class="stats-note" style="text-align:left" data-updated></p>
      </div>
"@
  }
  if ($g.details -and $g.details.Count) {
    $rows = ($g.details | ForEach-Object { "<div><dt>$(E $_.label)</dt><dd>$(E $_.value)</dd></div>" }) -join "`n"
    $aside += "<div class=""panel""><h3>Details</h3><dl class=""kv"">`n$rows`n</dl></div>"
  }
  $aside += (PlayButton $g "btn-accent")

  $badgeRow = "<div class=""btn-row"" style=""gap:8px"">$(Badges $g)</div>"
  return @"
<section class="game-hero">
  $heroArt
  <div class="container">
    $badgeRow
    <h1 class="h-xl">$(E $g.name)</h1>
    <p class="lead">$(E $g.tagline)</p>
    <div class="btn-row">
      $(PlayButton $g "btn-accent")
      <a class="btn btn-ghost" href="#about">About the game</a>
    </div>
  </div>
</section>

<section class="section" id="about">
  <div class="container game-layout">
    <div class="prose">
$($sections -join "`n`n")
    </div>
    <aside class="game-aside">
$($aside -join "`n")
    </aside>
  </div>
</section>

<section class="cta-band">
  <h2 class="h-lg">More from Soel</h2>
  <p class="lead">See everything we've made, and what's coming next.</p>
  <div class="btn-row"><a class="btn btn-ghost" href="/#games">All games</a></div>
</section>
"@
}

function ImageSize($webPath) {
  try {
    Add-Type -AssemblyName System.Drawing
    $file = Join-Path $out ($webPath.TrimStart('/').Replace('/', '\'))
    $img = [System.Drawing.Image]::FromFile($file)
    $s = "$($img.Width)&times;$($img.Height)"
    $img.Dispose()
    return $s
  } catch { return "" }
}

function PressArt($games) {
  $seen = @{}
  $cards = @()
  foreach ($g in $games) {
    $imgs = @()
    if ($g.heroImage) { $imgs += [pscustomobject]@{ image = $g.heroImage; alt = $g.imageAlt } }
    if ($g.gallery) { $imgs += $g.gallery }
    foreach ($im in $imgs) {
      if (-not $im.image -or $seen.ContainsKey($im.image)) { continue }
      $seen[$im.image] = $true
      $ext = [IO.Path]::GetExtension($im.image).TrimStart('.').ToUpper()
      $size = ImageSize $im.image
      $cards += @"
      <div class="asset">
        <div class="asset-preview cover"><img src="$(E $im.image)" alt="$(E $im.alt)" loading="lazy"></div>
        <div class="asset-body"><div><strong>$(E $g.name)</strong><span>$ext $(if ($size) { "&middot; $size" })</span></div><a class="btn btn-ghost btn-sm" href="$(E $im.image)" download>{{icon:download}} Download</a></div>
      </div>
"@
    }
  }
  return "<div class=""asset-grid"">`n$($cards -join "`n")`n</div>"
}

# ---------- load games ----------

$gamesPath = Join-Path $out "data\games.json"
$allGames = @(([IO.File]::ReadAllText($gamesPath) | ConvertFrom-Json).games)
foreach ($g in $allGames) {
  if ($g.slug -notmatch '^[a-z0-9]+(-[a-z0-9]+)*$') { throw "Game '$($g.name)' has an invalid slug '$($g.slug)'. Use lowercase letters, numbers and dashes." }
}
$visible = @($allGames | Where-Object { $_.visible })
$liveVisible = @($visible | Where-Object { IsLive $_ })
$heroGame = $visible | Where-Object { $_.hero } | Select-Object -First 1
if (-not $heroGame) { $heroGame = $liveVisible | Select-Object -First 1 }
$featuredGame = $visible | Where-Object { $_.featured -and $_ -ne $heroGame } | Select-Object -First 1
$teaserGame = $visible | Where-Object { -not (IsLive $_) } | Select-Object -First 1

$gameTokens = @{
  "{{games:hero}}"        = HeroSection $heroGame
  "{{games:featured}}"    = FeaturedSection $featuredGame
  "{{games:cards}}"       = "<div class=""game-grid"">`n$(($visible | ForEach-Object { Card $_ }) -join "`n")`n    </div>"
  "{{games:teaser}}"      = TeaserSection $teaserGame
  "{{games:footer}}"      = ($visible | ForEach-Object { "<li><a href=""/games/$(E $_.slug)/"">$(E $_.name)</a></li>" }) -join "`n            "
  "{{games:names}}"       = E (($liveVisible | ForEach-Object { $_.name }) -join ", ")
  "{{games:indev_names}}" = E ((@($visible | Where-Object { -not (IsLive $_) }) | ForEach-Object { $_.name }) -join ", ")
  "{{games:press_art}}"   = PressArt $visible
}

# ---------- render ----------

$layout = [IO.File]::ReadAllText((Join-Path $src "layout.html"))
$navKeys = "games", "studio", "news", "careers", "contact"
$built = New-Object System.Collections.Generic.List[string]

function Render($meta, $body, $rel) {
  $path = "/" + ($rel -replace 'index\.html$', '')
  if ($rel -eq "404.html") { $path = "/404.html" }
  $og = $meta.og_image; if (-not $og) { $og = "/assets/games/hungry-cube-night.jpg" }

  $html = $layout.Replace("{{body}}", $body)
  foreach ($k in $gameTokens.Keys) { $html = $html.Replace($k, $gameTokens[$k]) }
  $html = $html.Replace("{{title}}", (E $meta.title)).Replace("{{description}}", (E $meta.description))
  $html = $html.Replace("{{path}}", $path).Replace("{{og_image}}", $og)
  $html = $html.Replace("{{body_class}}", $meta.body_class).Replace("{{body_style}}", $meta.body_style)
  foreach ($k in $navKeys) {
    $val = ""; if ($meta.nav -eq $k) { $val = 'aria-current="page"' }
    $html = $html.Replace("{{current:$k}}", $val)
  }
  foreach ($k in $icons.Keys) { $html = $html.Replace("{{icon:$k}}", $icons[$k]) }

  # Tell screen reader users when a link opens a new tab.
  $html = [regex]::Replace($html, '<a\b([^>]*\btarget="_blank"[^>]*)>(.*?)</a>', {
    param($m)
    $attrs = $m.Groups[1].Value
    if ($attrs -match 'aria-label="([^"]*)"') {
      $attrs = $attrs.Replace($matches[0], "aria-label=""$($matches[1]) (opens in a new tab)""")
      return "<a$attrs>$($m.Groups[2].Value)</a>"
    }
    return "<a$attrs>$($m.Groups[2].Value)<span class=""sr-only""> (opens in a new tab)</span></a>"
  }, 'Singleline')

  $left = [regex]::Matches($html, '\{\{[a-z_:]+\}\}') | ForEach-Object { $_.Value } | Select-Object -Unique
  if ($left) { throw "Unknown token(s) in ${rel}: $($left -join ', ')" }

  $dest = Join-Path $out $rel
  New-Item -ItemType Directory -Force (Split-Path $dest) | Out-Null
  [IO.File]::WriteAllText($dest, $html, $utf8)
  if ($rel -ne "404.html") { $built.Add($path) }
}

# Generated game pages are rebuilt from scratch so hidden games disappear.
$gamesOut = Join-Path $out "games"
if (Test-Path $gamesOut) { Remove-Item $gamesOut -Recurse -Force }

$pagesDir = Join-Path $src "pages"
Get-ChildItem $pagesDir -Recurse -Filter *.html | ForEach-Object {
  $raw = [IO.File]::ReadAllText($_.FullName)
  $m = [regex]::Match($raw, '^\s*<!--(.*?)-->', 'Singleline')
  if (-not $m.Success) { throw "Missing settings block in $($_.FullName)" }
  $meta = @{ title = "Soel"; description = ""; nav = ""; body_class = ""; body_style = ""; og_image = "" }
  foreach ($line in $m.Groups[1].Value -split "`n") {
    if ($line -match '^\s*([a-z_]+)\s*:\s*(.+?)\s*$') { $meta[$matches[1]] = $matches[2] }
  }
  $rel = $_.FullName.Substring($pagesDir.Length).TrimStart('\', '/').Replace('\', '/')
  Render $meta $raw.Substring($m.Length).Trim("`r", "`n") $rel
}

foreach ($g in $visible) {
  $style = ""
  if ($g.accent -match '^#[0-9a-fA-F]{3,8}$') { $style = " style=""--accent: $($g.accent)""" }
  $og = $g.heroImage; if (-not $og) { $og = $g.image }
  $desc = $g.tagline; if (-not $desc) { $desc = $g.blurb }
  $meta = @{ title = "$($g.name) $([char]0x2014) Soel"; description = $desc; nav = "games"; body_class = "accented"; body_style = $style; og_image = $og }
  Render $meta (GamePage $g) "games/$($g.slug)/index.html"
}

# The games list lives on the home page now; old /games/ links redirect there.
$redirect = '<!doctype html><html lang="en"><head><meta charset="utf-8"><title>Games - Soel</title><link rel="canonical" href="https://soel.gg/#games"><meta http-equiv="refresh" content="0; url=/#games"><meta name="robots" content="noindex"><script>location.replace("/#games")</script></head><body><a href="/#games">See our games</a></body></html>'
New-Item -ItemType Directory -Force $gamesOut | Out-Null
[IO.File]::WriteAllText((Join-Path $gamesOut "index.html"), $redirect, $utf8)

# Sitemap
$urls = ($built | Sort-Object | ForEach-Object { "  <url><loc>https://soel.gg$_</loc></url>" }) -join "`n"
[IO.File]::WriteAllText((Join-Path $out "sitemap.xml"), "<?xml version=""1.0"" encoding=""UTF-8""?>`n<urlset xmlns=""http://www.sitemaps.org/schemas/sitemap/0.9"">`n$urls`n</urlset>`n", $utf8)
[IO.File]::WriteAllText((Join-Path $out "robots.txt"), "User-agent: *`nDisallow: /admin/`nSitemap: https://soel.gg/sitemap.xml`n", $utf8)

"Built $($built.Count + 1) pages into site/ ($($visible.Count) of $($allGames.Count) games visible)"
