@echo off
chcp 65001 >nul
cd /d "%~dp0"
echo === 1. Descargando imagenes oficiales ===
powershell -NoProfile -ExecutionPolicy Bypass -File "descargar_imagenes.ps1"

echo.
echo === 2. Verificando Git y subiendo a GitHub (aeko-files) ===
git --version >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git no esta instalado o no esta en el PATH.
    pause
    exit /b 1
)

cd /d "D:\Noticias"
git config --global --add safe.directory D:/Noticias
if not exist ".git" git init
git remote set-url origin https://github.com/DanserAlvis/aeko-files.git 2>nul
if errorlevel 1 git remote add origin https://github.com/DanserAlvis/aeko-files.git
git branch -M main
git add -A "2026-12/recomendacion-gundam-unicorn"
git commit -m "Agregar recomendacion y guia de Mobile Suit Gundam Unicorn"
git push -u origin main

echo.
echo === Listo ===
pause
