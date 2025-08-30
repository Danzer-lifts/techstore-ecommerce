# Simple HTTP Server for TechStore E-commerce Website
# This will make your website available on localhost

$port = 8000
$ip = "10.83.19.177"

Clear-Host
Write-Host ""
Write-Host "TechStore E-commerce Website" -ForegroundColor Green
Write-Host "================================" -ForegroundColor Green
Write-Host ""

# Verify files exist
if (!(Test-Path "index.html")) {
    Write-Host "❌ Error: Project files not found!" -ForegroundColor Red
    Write-Host "Make sure you're in the ecommerce-project folder." -ForegroundColor Yellow
    pause
    exit
}

Write-Host "✅ Website files found!" -ForegroundColor Green
Write-Host ""

# Display server information
Write-Host "🌐 Starting localhost server..." -ForegroundColor Cyan
Write-Host ""
Write-Host "📱 Access your website at:" -ForegroundColor White
Write-Host "   http://localhost:$port" -ForegroundColor Magenta
Write-Host ""
Write-Host "🌍 Share with friends (same Wi-Fi):" -ForegroundColor White
Write-Host "   http://$ip`:$port" -ForegroundColor Magenta
Write-Host ""
Write-Host "🛑 Press Ctrl+C to stop the server" -ForegroundColor Red
Write-Host ""

# Open website in browser
Start-Process "http://localhost:$port"

# Simple HTTP server implementation
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Prefixes.Add("http://$ip`:$port/")

try {
    $listener.Start()
    Write-Host "✅ Server started successfully!" -ForegroundColor Green
    Write-Host "📊 Server log:" -ForegroundColor Yellow
    Write-Host ""

    while ($true) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        $path = $request.Url.LocalPath
        if ($path -eq "/") { $path = "/index.html" }
        
        $filePath = Join-Path (Get-Location) $path.TrimStart('/')
        $timestamp = Get-Date -Format "HH:mm:ss"
        
        Write-Host "[$timestamp] 📄 Serving: $path" -ForegroundColor Gray
        
        if (Test-Path $filePath) {
            $extension = [System.IO.Path]::GetExtension($filePath).ToLower()
            $contentType = switch ($extension) {
                ".html" { "text/html; charset=utf-8" }
                ".css"  { "text/css; charset=utf-8" }
                ".js"   { "application/javascript; charset=utf-8" }
                ".png"  { "image/png" }
                ".jpg"  { "image/jpeg" }
                ".gif"  { "image/gif" }
                default { "text/plain" }
            }
            
            $content = [System.IO.File]::ReadAllBytes($filePath)
            $response.ContentType = $contentType
            $response.ContentLength64 = $content.Length
            $response.StatusCode = 200
            $response.OutputStream.Write($content, 0, $content.Length)
            
            Write-Host "    ✅ Success ($($content.Length) bytes)" -ForegroundColor Green
        }
        else {
            Write-Host "    ❌ File not found" -ForegroundColor Red
            $response.StatusCode = 404
            $html404 = @"
<!DOCTYPE html>
<html>
<head>
    <title>404 - TechStore</title>
    <style>
        body { font-family: Arial; text-align: center; padding: 50px; background: #f8f9fa; }
        .error { background: white; padding: 2rem; border-radius: 10px; box-shadow: 0 2px 10px rgba(0,0,0,0.1); max-width: 500px; margin: 0 auto; }
        .error h1 { color: #e74c3c; }
        .error a { color: #2c5aa0; text-decoration: none; }
    </style>
</head>
<body>
    <div class="error">
        <h1>404 - Page Not Found</h1>
        <p>The page you're looking for doesn't exist.</p>
        <a href="/">← Back to TechStore Homepage</a>
    </div>
</body>
</html>
"@
            $errorBytes = [System.Text.Encoding]::UTF8.GetBytes($html404)
            $response.ContentType = "text/html; charset=utf-8"
            $response.OutputStream.Write($errorBytes, 0, $errorBytes.Length)
        }
        
        $response.Close()
    }
}
catch {
    Write-Host ""
    Write-Host "❌ Server error: $_" -ForegroundColor Red
    
    if ($_.Exception.Message -like "*denied*") {
        Write-Host ""
        Write-Host "💡 Try running as Administrator:" -ForegroundColor Yellow
        Write-Host "   1. Right-click PowerShell → 'Run as Administrator'" -ForegroundColor White
        Write-Host "   2. Navigate to project folder" -ForegroundColor White
        Write-Host "   3. Run: .\localhost-server.ps1" -ForegroundColor White
    }
}
finally {
    if ($listener -and $listener.IsListening) {
        $listener.Stop()
    }
    Write-Host ""
    Write-Host "🛑 Server stopped. Thanks for using TechStore!" -ForegroundColor Red
    Write-Host ""
    pause
}
