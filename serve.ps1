# Tiny web server for the game. Uses only what ships with Windows.
param([int]$Port = 8765, [switch]$NoBrowser)

$root = $PSScriptRoot
$url = "http://localhost:$Port/"
$types = @{ ".html" = "text/html; charset=utf-8"; ".jpg" = "image/jpeg"; ".jpeg" = "image/jpeg"; ".png" = "image/png"; ".webp" = "image/webp" }

$server = New-Object System.Net.HttpListener
$server.Prefixes.Add($url)
try { $server.Start() }
catch {
  Write-Host "Port $Port is already in use. The game may already be running in another window."
  if (-not $NoBrowser) { Start-Process $url }
  Read-Host "Press Enter to close"
  exit 1
}

Write-Host "Game running at $url"
Write-Host "Keep this window open while you play. Close it to stop."
if (-not $NoBrowser) { Start-Process $url }

while ($server.IsListening) {
  $context = $server.GetContext()
  $response = $context.Response
  try {
    $path = [Uri]::UnescapeDataString($context.Request.Url.AbsolutePath).TrimStart("/")
    if (-not $path) { $path = "index.html" }
    $file = [IO.Path]::GetFullPath((Join-Path $root $path))
    # only serve the page and pictures from inside this folder
    $type = $types[[IO.Path]::GetExtension($file).ToLower()]
    if ($type -and $file.StartsWith($root + "\") -and (Test-Path -LiteralPath $file -PathType Leaf)) {
      $bytes = [IO.File]::ReadAllBytes($file)
      $response.ContentType = $type
      $response.ContentLength64 = $bytes.Length
      $response.OutputStream.Write($bytes, 0, $bytes.Length)
    } else {
      $response.StatusCode = 404
    }
  } catch {
    Write-Host "Request failed: $_"
  } finally {
    try { $response.Close() } catch {}
  }
}
