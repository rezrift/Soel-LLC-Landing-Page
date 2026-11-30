# Fetches live player counts and visits from Roblox for every game in
# site/data/games.json that has a placeId, and writes site/data/stats.json.
#
#   playing      players in the game right now
#   visits       lifetime visits
#   peakPlaying  highest "playing" this script has seen (since peakTrackingStartedAt)
#
# If Roblox doesn't answer for a game, its previous numbers are kept.
# Run:  powershell -ExecutionPolicy Bypass -File scripts/update-stats.ps1

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$gamesPath = Join-Path $root "site\data\games.json"
$statsPath = Join-Path $root "site\data\stats.json"
$utf8 = New-Object System.Text.UTF8Encoding($false)
$now = (Get-Date).ToUniversalTime().ToString("yyyy-MM-ddTHH:mm:ss.fffZ")

$games = @(([IO.File]::ReadAllText($gamesPath) | ConvertFrom-Json).games | Where-Object { $_.placeId })

$prev = @{}
if (Test-Path $statsPath) {
  $old = [IO.File]::ReadAllText($statsPath) | ConvertFrom-Json
  if ($old.games) { foreach ($p in $old.games.PSObject.Properties) { $prev[$p.Name] = $p.Value } }
}

function Get-Json($url) {
  for ($i = 1; $i -le 3; $i++) {
    try { return Invoke-RestMethod -Uri $url -TimeoutSec 20 -Headers @{ "User-Agent" = "soel-site-stats" } }
    catch { if ($i -eq 3) { Write-Warning "Failed: $url ($($_.Exception.Message))"; return $null }; Start-Sleep -Seconds (2 * $i) }
  }
}

# Place ID -> universe ID (remembered in stats.json so we only look it up once).
$universe = @{}
foreach ($g in $games) {
  $p = $prev[$g.slug]
  if ($p -and $p.universeId -and $p.placeId -eq $g.placeId) { $universe[$g.slug] = [int64]$p.universeId; continue }
  $u = Get-Json "https://apis.roblox.com/universes/v1/places/$($g.placeId)/universe"
  if ($u -and $u.universeId) { $universe[$g.slug] = [int64]$u.universeId }
}

$live = @{}
$ids = @($universe.Values | Select-Object -Unique)
if ($ids.Count) {
  $resp = Get-Json ("https://games.roblox.com/v1/games?universeIds=" + ($ids -join ","))
  if ($resp -and $resp.data) { foreach ($d in $resp.data) { $live[[int64]$d.id] = $d } }
}

$out = [ordered]@{}
$updated = 0
foreach ($g in $games) {
  $p = $prev[$g.slug]
  $entry = [ordered]@{}
  $uid = $universe[$g.slug]
  $d = $null; if ($uid) { $d = $live[$uid] }
  if ($d) {
    $entry.playing = [int]$d.playing
    $entry.visits = [int64]$d.visits
    $updated++
  } elseif ($p) {
    $entry.playing = $p.playing
    $entry.visits = $p.visits
  }
  $oldPeak = 0; if ($p -and $p.peakPlaying) { $oldPeak = [int]$p.peakPlaying }
  if ($null -ne $entry.playing) { $entry.peakPlaying = [math]::Max($oldPeak, [int]$entry.playing) } elseif ($oldPeak) { $entry.peakPlaying = $oldPeak }
  $entry.peakTrackingStartedAt = $(if ($p -and $p.peakTrackingStartedAt) { $p.peakTrackingStartedAt } else { $now })
  if ($uid) { $entry.universeId = $uid }
  $entry.placeId = $g.placeId
  $out[$g.slug] = $entry
}

$stats = [ordered]@{ generatedAt = $now; games = $out }
[IO.File]::WriteAllText($statsPath, ($stats | ConvertTo-Json -Depth 5) + "`n", $utf8)
"Updated $updated of $($games.Count) games"
if ($games.Count -and $updated -eq 0) { exit 1 }
