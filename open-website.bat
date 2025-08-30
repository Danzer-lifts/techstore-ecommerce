@echo off
cls
echo.
echo ============================================
echo    TechStore E-commerce Website
echo ============================================
echo.
echo Opening your website in the browser...
echo.
echo Your website features:
echo  - Product catalog with 12 items
echo  - Shopping cart functionality  
echo  - Responsive design
echo  - Search and filtering
echo  - Checkout process
echo.
echo Note: This opens the website directly from files.
echo For full sharing capabilities, install Python
echo and run the server scripts.
echo.

REM Open the website
start "" "index.html"

echo Website opened in your default browser!
echo.
echo To share with friends:
echo 1. Install Python from python.org
echo 2. Run: python -m http.server 8000  
echo 3. Share: http://10.83.19.177:8000
echo.
pause
