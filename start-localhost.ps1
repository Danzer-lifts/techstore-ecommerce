# TechStore Website - Localhost Server
# Simple HTTP server to host your e-commerce website

$port = 8000

Write-Host "TechStore E-commerce Website Server" -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Green
Write-Host ""

if (!(Test-Path "index.html")) {
    Write-Host "Error: index.html not found!" -ForegroundColor Red
    pause
    exit
}

Write-Host "Website files found!" -ForegroundColor Green
Write-Host ""
Write-Host "Starting server on port $port..." -ForegroundColor Cyan
Write-Host ""
Write-Host "Your website is available at:" -ForegroundColor White
Write-Host "  http://localhost:$port" -ForegroundColor Magenta
Write-Host ""
Write-Host "Share with friends (same Wi-Fi):" -ForegroundColor White
Write-Host "  http://10.83.19.177:$port" -ForegroundColor Magenta
Write-Host ""
Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Red
Write-Host ""

# Open in browser
Start-Process "http://localhost:$port"

# Start HTTP listener
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://+:$port/")

try {
    $listener.Start()
    Write-Host "Server running successfully!" -ForegroundColor Green
    Write-Host ""

    while ($true) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        $path = $request.Url.LocalPath
        if ($path -eq "/") { $path = "/index.html" }
        
        $filePath = Join-Path (Get-Location) $path.TrimStart('/')
        
        Write-Host "Request: $path" -ForegroundColor Gray
        
        if (Test-Path $filePath) {
            $extension = [System.IO.Path]::GetExtension($filePath).ToLower()
            $contentType = switch ($extension) {
                ".html" { "text/html" }
                ".css"  { "text/css" }
                ".js"   { "application/javascript" }
                default { "text/plain" }
            }
            
            $content = [System.IO.File]::ReadAllBytes($filePath)
            $response.ContentType = $contentType
            $response.ContentLength64 = $content.Length
            $response.StatusCode = 200
            $response.OutputStream.Write($content, 0, $content.Length)
        }
        else {
            $response.StatusCode = 404
            $errorContent = [System.Text.Encoding]::UTF8.GetBytes("404 - File Not Found")
            $response.OutputStream.Write($errorContent, 0, $errorContent.Length)
        }
        
        $response.Close()
    }
}
catch {
    Write-Host "Error: $_" -ForegroundColor Red
    Write-Host ""
    Write-Host "Try running PowerShell as Administrator" -ForegroundColor Yellow
}
finally {
    if ($listener -and $listener.IsListening) {
        $listener.Stop()
    }
    pause
}
