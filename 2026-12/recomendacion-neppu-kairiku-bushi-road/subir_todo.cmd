@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

echo [1/4] Descargando imagenes...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0descargar_imagenes.ps1"

echo.
echo [2/4] Verificando Git...
where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git no esta instalado o no esta en el PATH.
    pause
    exit /b 1
)

cd /d "D:\Noticias"
git config --global --add safe.directory D:/Noticias >nul 2>&1
git remote get-url origin >nul 2>&1
if errorlevel 1 (
    git remote add origin https://github.com/DanserAlvis/aeko-files.git
)
git branch -M main

echo.
echo [3/4] Agregando cambios y haciendo commit...
git add -A "2026-12/recomendacion-neppu-kairiku-bushi-road"
git commit -m "Agrega recomendacion: Neppu Kairiku Bushi Road"

echo.
echo [4/4] Subiendo a GitHub...
git push -u origin main

echo.
pause
