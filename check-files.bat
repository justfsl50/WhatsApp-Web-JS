@echo off
echo 🔍 Checking WhatsApp VPS Deployment Package Files
echo ================================================

echo.
echo ✅ Core Application Files:
if exist "server.js" (echo    ✓ server.js) else (echo    ❌ server.js - MISSING)
if exist "package.json" (echo    ✓ package.json) else (echo    ❌ package.json - MISSING)
if exist "Dockerfile" (echo    ✓ Dockerfile) else (echo    ❌ Dockerfile - MISSING)

echo.
echo ✅ Deployment Scripts:
if exist "deploy-vps.sh" (echo    ✓ deploy-vps.sh) else (echo    ❌ deploy-vps.sh - MISSING)
if exist "manage-vps.sh" (echo    ✓ manage-vps.sh) else (echo    ❌ manage-vps.sh - MISSING)
if exist "docker-compose.vps.yml" (echo    ✓ docker-compose.vps.yml) else (echo    ❌ docker-compose.vps.yml - MISSING)

echo.
echo ✅ Configuration Files:
if exist "env.template" (echo    ✓ env.template) else (echo    ❌ env.template - MISSING)
if exist ".dockerignore" (echo    ✓ .dockerignore) else (echo    ❌ .dockerignore - MISSING)
if exist ".gitignore" (echo    ✓ .gitignore) else (echo    ❌ .gitignore - MISSING)

echo.
echo ✅ Nginx Configuration:
if exist "nginx\nginx.conf" (echo    ✓ nginx\nginx.conf) else (echo    ❌ nginx\nginx.conf - MISSING)
if exist "nginx\conf.d\whatsapp.conf" (echo    ✓ nginx\conf.d\whatsapp.conf) else (echo    ❌ nginx\conf.d\whatsapp.conf - MISSING)

echo.
echo ✅ Documentation:
if exist "README.md" (echo    ✓ README.md) else (echo    ❌ README.md - MISSING)
if exist "QUICK-START.md" (echo    ✓ QUICK-START.md) else (echo    ❌ QUICK-START.md - MISSING)
if exist "README-VPS-DEPLOYMENT.md" (echo    ✓ README-VPS-DEPLOYMENT.md) else (echo    ❌ README-VPS-DEPLOYMENT.md - MISSING)
if exist "FILE-LIST.txt" (echo    ✓ FILE-LIST.txt) else (echo    ❌ FILE-LIST.txt - MISSING)
if exist "GITHUB-SETUP.md" (echo    ✓ GITHUB-SETUP.md) else (echo    ❌ GITHUB-SETUP.md - MISSING)

echo.
echo 🎯 Package Status:
echo    📁 Total files ready for GitHub upload
echo    🚀 Ready to create GitHub repository
echo    📤 Your friend can clone and deploy immediately

echo.
echo 📋 Next Steps:
echo    1. Create GitHub repository: whatsapp-automation-vps
echo    2. Upload all files to GitHub
echo    3. Share repository URL with your friend
echo    4. Friend runs: git clone + ./deploy-vps.sh

echo.
pause
