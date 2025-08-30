@echo off
echo.
echo 🚀 Starting TechStore E-commerce Website...
echo.

REM Check if Python is available
python --version >nul 2>&1
if %errorlevel% == 0 (
    echo ✅ Found Python! Starting server...
    echo.
    echo 📱 Your website will be available at:
    echo    http://localhost:8000
    echo.
    echo 🌍 To share with friends on the same Wi-Fi:
    for /f "tokens=2 delims=:" %%i in ('ipconfig ^| findstr /c:"IPv4 Address"') do (
        set IP=%%i
        setlocal enabledelayedexpansion
        set IP=!IP: =!
        echo    http://!IP!:8000
    )
    echo.
    echo ⏹️  Press Ctrl+C to stop the server
    echo.
    echo 🌐 Opening website in your browser...
    start http://localhost:8000
    python -m http.server 8000
    goto :end
)

REM Check if Node.js is available
node --version >nul 2>&1
if %errorlevel% == 0 (
    echo ✅ Found Node.js! Installing serve...
    npm install -g serve
    echo.
    echo 📱 Your website will be available at:
    echo    http://localhost:3000
    echo.
    echo ⏹️  Press Ctrl+C to stop the server
    echo.
    start http://localhost:3000
    serve -s . -p 3000
    goto :end
)

echo ❌ Neither Python nor Node.js found!
echo.
echo 💡 Install one of these to run a local server:
echo    - Python: https://www.python.org/downloads/
echo    - Node.js: https://nodejs.org/
echo.
echo 🔧 Alternative: Open index.html directly in your browser
echo    (Limited functionality, but works for basic testing)
echo.
start index.html

:end
pause
