# Simple HTTP Server for E-commerce Project
# Run this script to start a local server and share with friends

param(
    [int]$Port = 8080
)

Write-Host "🚀 Starting TechStore E-commerce Website..." -ForegroundColor Green
Write-Host "📁 Project Directory: $PWD" -ForegroundColor Yellow

# Check if the main files exist
if (!(Test-Path "index.html")) {
    Write-Host "❌ Error: index.html not found in current directory!" -ForegroundColor Red
    exit 1
}

Write-Host "✅ Found index.html" -ForegroundColor Green

# Get local IP address for sharing with friends
$localIP = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object {$_.IPAddress -like "192.168.*" -or $_.IPAddress -like "10.*"} | Select-Object -First 1).IPAddress

if (!$localIP) {
    $localIP = "localhost"
}

# Create a simple HTTP listener
Add-Type -AssemblyName System.Net.Http

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://+:$Port/")

try {
    $listener.Start()
    Write-Host "🌐 Server started successfully!" -ForegroundColor Green
    Write-Host ""
    Write-Host "📱 Local Access (your computer):" -ForegroundColor Cyan
    Write-Host "   http://localhost:$Port" -ForegroundColor White
    Write-Host ""
    Write-Host "🌍 Network Access (share with friends):" -ForegroundColor Cyan
    Write-Host "   http://$localIP:$Port" -ForegroundColor White
    Write-Host ""
    Write-Host "📋 Instructions for friends:" -ForegroundColor Yellow
    Write-Host "   1. Make sure they're on the same Wi-Fi network" -ForegroundColor White
    Write-Host "   2. Give them this link: http://$localIP:$Port" -ForegroundColor White
    Write-Host "   3. They can browse your website from their devices!" -ForegroundColor White
    Write-Host ""
    Write-Host "⏹️  Press Ctrl+C to stop the server" -ForegroundColor Red
    Write-Host ""

    # Handle requests
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        $path = $request.Url.LocalPath
        if ($path -eq "/") { $path = "/index.html" }
        
        $filePath = Join-Path $PWD $path.TrimStart('/')
        
        Write-Host "📥 Request: $($request.HttpMethod) $path from $($request.RemoteEndPoint)" -ForegroundColor Gray
        
        if (Test-Path $filePath -PathType Leaf) {
            # Determine content type
            $extension = [System.IO.Path]::GetExtension($filePath).ToLower()
            $contentType = switch ($extension) {
                ".html" { "text/html" }
                ".css"  { "text/css" }
                ".js"   { "application/javascript" }
                ".png"  { "image/png" }
                ".jpg"  { "image/jpeg" }
                ".jpeg" { "image/jpeg" }
                ".gif"  { "image/gif" }
                ".ico"  { "image/x-icon" }
                default { "text/plain" }
            }
            
            try {
                $content = [System.IO.File]::ReadAllBytes($filePath)
                $response.ContentType = $contentType
                $response.ContentLength64 = $content.Length
                $response.StatusCode = 200
                $response.OutputStream.Write($content, 0, $content.Length)
            }
            catch {
                Write-Host "❌ Error reading file: $filePath" -ForegroundColor Red
                $response.StatusCode = 500
            }
        }
        else {
            Write-Host "❌ File not found: $filePath" -ForegroundColor Red
            $response.StatusCode = 404
            $errorContent = [System.Text.Encoding]::UTF8.GetBytes("404 - File Not Found")
            $response.OutputStream.Write($errorContent, 0, $errorContent.Length)
        }
        
        $response.Close()
    }
}
catch {
    Write-Host "❌ Error starting server: $_" -ForegroundColor Red
    if ($_.Exception.Message -like "*access*denied*" -or $_.Exception.Message -like "*permission*") {
        Write-Host "💡 Try running PowerShell as Administrator" -ForegroundColor Yellow
    }
}
finally {
    if ($listener.IsListening) {
        $listener.Stop()
    }
    Write-Host "🛑 Server stopped." -ForegroundColor Red
}
