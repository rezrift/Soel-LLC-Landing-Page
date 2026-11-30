param([string]$Root, [int]$Port = 4321)
$ErrorActionPreference = "Stop"
$Root = (Resolve-Path $Root).Path
$types = @{ ".html"="text/html; charset=utf-8"; ".css"="text/css; charset=utf-8"; ".js"="text/javascript; charset=utf-8"; ".json"="application/json; charset=utf-8"; ".png"="image/png"; ".jpg"="image/jpeg"; ".jpeg"="image/jpeg"; ".svg"="image/svg+xml"; ".ico"="image/x-icon"; ".webp"="image/webp"; ".txt"="text/plain; charset=utf-8"; ".xml"="application/xml"; ".yml"="text/yaml; charset=utf-8" }
$l = New-Object System.Net.HttpListener
$l.Prefixes.Add("http://localhost:$Port/")
$l.Start()
Write-Host "Serving $Root on http://localhost:$Port/"
while ($l.IsListening) {
  $ctx = $l.GetContext()
  try {
    $p = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath)
    $f = Join-Path $Root ($p.TrimStart('/').Replace('/', '\'))
    if (Test-Path $f -PathType Container) {
      if (-not $p.EndsWith('/')) { $ctx.Response.Redirect("$p/"); $ctx.Response.Close(); continue }
      $f = Join-Path $f "index.html"
    }
    $status = 200
    if (-not (Test-Path $f -PathType Leaf)) { $f = Join-Path $Root "404.html"; $status = 404 }
    $bytes = [IO.File]::ReadAllBytes($f)
    $ext = [IO.Path]::GetExtension($f).ToLower()
    $ctx.Response.StatusCode = $status
    $ctx.Response.ContentType = $(if ($types[$ext]) { $types[$ext] } else { "application/octet-stream" })
    $ctx.Response.Headers.Add("Cache-Control", "no-store")
    $ctx.Response.OutputStream.Write($bytes, 0, $bytes.Length)
    Write-Host "$status $p"
  } catch { $ctx.Response.StatusCode = 500; Write-Host "500 $($_.Exception.Message)" }
  finally { $ctx.Response.Close() }
}
