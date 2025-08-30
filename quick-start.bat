@echo off
echo.
echo 🚀 Starting TechStore Website Server...
echo.
echo 📱 Your website will be available at:
echo    Local: http://localhost:8000
echo    Share: http://10.83.19.177:8000
echo.
echo 📋 Send this link to friends: http://10.83.19.177:8000
echo    (Make sure they're on the same Wi-Fi)
echo.
echo 🌐 Opening website in browser...
start http://localhost:8000
echo.
echo ⏹️  Press Ctrl+C to stop the server
echo.
python -m http.server 8000
