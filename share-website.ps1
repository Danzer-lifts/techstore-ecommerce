# TechStore Website Sharing Server
# Double-click this file to start sharing your website with friends!

Write-Host ""
Write-Host "🚀 TechStore E-commerce Website Server" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Green
Write-Host ""

# Get your local IP address
$localIP = "10.83.19.177"  # Your actual IP address
$port = 8080

Write-Host "📁 Project Location: $PWD" -ForegroundColor Yellow
Write-Host ""

# Check if index.html exists
if (!(Test-Path "index.html")) {
    Write-Host "❌ Error: index.html not found!" -ForegroundColor Red
    Write-Host "Make sure you're running this from the ecommerce-project folder." -ForegroundColor Red
    pause
    exit
}

Write-Host "✅ Website files found!" -ForegroundColor Green
Write-Host ""

# Display access information
Write-Host "🌐 Your website is now available at:" -ForegroundColor Cyan
Write-Host ""
Write-Host "   For you (local access):" -ForegroundColor White
Write-Host "   http://localhost:$port" -ForegroundColor Magenta
Write-Host ""
Write-Host "   For friends (same Wi-Fi network):" -ForegroundColor White  
Write-Host "   http://$localIP`:$port" -ForegroundColor Magenta
Write-Host ""
Write-Host "📋 How to share with friends:" -ForegroundColor Yellow
Write-Host "   1. Make sure your friends are on the same Wi-Fi network" -ForegroundColor White
Write-Host "   2. Send them this link: http://$localIP`:$port" -ForegroundColor White
Write-Host "   3. They can browse your TechStore website!" -ForegroundColor White
Write-Host ""
Write-Host "🛑 Press Ctrl+C to stop sharing" -ForegroundColor Red
Write-Host ""

# Open the website in your default browser
Write-Host "🌐 Opening website in your browser..." -ForegroundColor Green
Start-Sleep 2
start "http://localhost:$port"

# Create and start HTTP listener
Add-Type -AssemblyName System.Net

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://*:$port/")

try {
    $listener.Start()
    Write-Host "✅ Server is running! Your friends can now access your website." -ForegroundColor Green
    Write-Host ""

    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        # Log the request
        $clientIP = $request.RemoteEndPoint.Address
        $requestPath = $request.Url.LocalPath
        $timestamp = Get-Date -Format "HH:mm:ss"
        
        Write-Host "[$timestamp] 📥 $clientIP requested: $requestPath" -ForegroundColor Gray
        
        # Handle the request
        if ($requestPath -eq "/") { $requestPath = "/index.html" }
        $filePath = Join-Path $PWD $requestPath.TrimStart('/')
        
        if (Test-Path $filePath -PathType Leaf) {
            try {
                # Get file content
                $content = [System.IO.File]::ReadAllBytes($filePath)
                
                # Set content type based on file extension
                $extension = [System.IO.Path]::GetExtension($filePath).ToLower()
                $contentType = switch ($extension) {
                    ".html" { "text/html; charset=utf-8" }
                    ".css"  { "text/css; charset=utf-8" }
                    ".js"   { "application/javascript; charset=utf-8" }
                    ".png"  { "image/png" }
                    ".jpg"  { "image/jpeg" }
                    ".jpeg" { "image/jpeg" }
                    ".gif"  { "image/gif" }
                    ".ico"  { "image/x-icon" }
                    default { "text/plain; charset=utf-8" }
                }
                
                $response.ContentType = $contentType
                $response.ContentLength64 = $content.Length
                $response.StatusCode = 200
                $response.OutputStream.Write($content, 0, $content.Length)
                
                Write-Host "    ✅ Served successfully" -ForegroundColor Green
            }
            catch {
                Write-Host "    ❌ Error serving file: $_" -ForegroundColor Red
                $response.StatusCode = 500
            }
        }
        else {
            Write-Host "    ❌ File not found: $filePath" -ForegroundColor Red
            $response.StatusCode = 404
            $errorHtml = @"
<!DOCTYPE html>
<html>
<head><title>404 - Not Found</title></head>
<body style="font-family: Arial; text-align: center; padding: 50px;">
    <h1>404 - Page Not Found</h1>
    <p>The requested file was not found.</p>
    <a href="/">← Back to TechStore Homepage</a>
</body>
</html>
"@
            $errorBytes = [System.Text.Encoding]::UTF8.GetBytes($errorHtml)
            $response.ContentType = "text/html; charset=utf-8"
            $response.OutputStream.Write($errorBytes, 0, $errorBytes.Length)
        }
        
        $response.Close()
    }
}
catch {
    Write-Host ""
    Write-Host "❌ Server error: $_" -ForegroundColor Red
    
    if ($_.Exception.Message -like "*access*denied*" -or $_.Exception.Message -like "*permission*") {
        Write-Host ""
        Write-Host "💡 Solution: Run PowerShell as Administrator" -ForegroundColor Yellow
        Write-Host "   1. Right-click PowerShell" -ForegroundColor White
        Write-Host "   2. Select 'Run as Administrator'" -ForegroundColor White
        Write-Host "   3. Navigate to your project folder" -ForegroundColor White
        Write-Host "   4. Run this script again" -ForegroundColor White
    }
    
    if ($_.Exception.Message -like "*port*" -or $_.Exception.Message -like "*address*") {
        Write-Host ""
        Write-Host "💡 Port $port might be in use. Try a different port:" -ForegroundColor Yellow
        Write-Host "   ./share-website.ps1 -Port 8081" -ForegroundColor White
    }
}
finally {
    if ($listener -and $listener.IsListening) {
        $listener.Stop()
        Write-Host ""
        Write-Host "🛑 Server stopped." -ForegroundColor Red
    }
    Write-Host ""
    Write-Host "👋 Thanks for using TechStore!" -ForegroundColor Green
    pause
}
