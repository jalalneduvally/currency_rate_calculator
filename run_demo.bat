@echo off
echo Starting Currency Rate Calculator Demo...
echo.
echo Make sure you have:
echo 1. Flutter SDK installed
echo 2. Firebase project configured
echo 3. API keys set up
echo.
echo Running with demo configuration...
echo.

flutter run --dart-define=BASE_URL=https://api.exconvert.com --dart-define=ACCESS_KEY=270ca084-96a82de7-ae4aff0f-60b941d9

pause
