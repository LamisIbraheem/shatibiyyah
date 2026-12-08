# Tiny static file server for the Shatibiyyah recitation app.
# The microphone only works on https:// or http://localhost, so open the app through this.
# Usage:  powershell -ExecutionPolicy Bypass -File serve.ps1   [-Port 8000]
param([int]$Port = 8000)

$root = $PSScriptRoot
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$Port/")
$listener.Start()
Write-Host "Serving $root at http://localhost:$Port/   (close this window to stop)"
if (-not $env:NO_BROWSER) {
  # Speech recognition only works in Chrome or Edge (not Brave/Firefox), so prefer those.
  $url = "http://localhost:$Port/"
  $browsers = @(
    "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Google\Chrome\Application\chrome.exe",
    "$env:LocalAppData\Google\Chrome\Application\chrome.exe",
    "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe",
    "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
  )
  $exe = $browsers | Where-Object { $_ -and (Test-Path -LiteralPath $_) } | Select-Object -First 1
  if ($exe) { Start-Process -FilePath $exe -ArgumentList $url } else { Start-Process $url }
}

$mime = @{
  '.html' = 'text/html; charset=utf-8'; '.js' = 'application/javascript; charset=utf-8'
  '.css'  = 'text/css; charset=utf-8';  '.pdf' = 'application/pdf'
  '.json' = 'application/json';         '.txt' = 'text/plain; charset=utf-8'
  '.png'  = 'image/png';                '.svg' = 'image/svg+xml'; '.ico' = 'image/x-icon'
  '.webmanifest' = 'application/manifest+json'; '.jpg' = 'image/jpeg'
}

try {
  while ($listener.IsListening) {
    $ctx = $listener.GetContext()
    $res = $ctx.Response
    try {
      $path = [Uri]::UnescapeDataString($ctx.Request.Url.AbsolutePath).TrimStart('/')
      if ([string]::IsNullOrEmpty($path)) { $path = 'index.html' }
      $file = [IO.Path]::GetFullPath((Join-Path $root $path))
      if ($file.StartsWith($root) -and (Test-Path -LiteralPath $file -PathType Leaf)) {
        $bytes = [IO.File]::ReadAllBytes($file)
        $ext = [IO.Path]::GetExtension($file).ToLower()
        $res.ContentType = if ($mime.ContainsKey($ext)) { $mime[$ext] } else { 'application/octet-stream' }
        $res.Headers.Add('Cache-Control', 'no-cache')
        $res.OutputStream.Write($bytes, 0, $bytes.Length)
      } else {
        $res.StatusCode = 404
      }
    } catch { $res.StatusCode = 500 }
    $res.Close()
  }
} finally { $listener.Stop() }
