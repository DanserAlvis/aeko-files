@echo off
chcp 65001 >nul

echo ========================================================
echo  Subiendo noticia: Fate/EXTRA Record - Demo Steam (2026-12)
echo ========================================================
echo.

cd /d "%~dp0"

echo [1/3] Descargando y validando imagenes con PowerShell...
powershell -NoProfile -ExecutionPolicy Bypass -File "descargar_imagenes.ps1"

echo.
echo [2/3] Preparando Git y el repositorio...
where git >nul 2>nul
if errorlevel 1 (
    echo [ERROR] Git no esta instalado o no esta en el PATH.
    pause
    exit /b 1
)

git config --global --get-all safe.directory 2>nul | findstr /i "D:/Noticias" >nul
if errorlevel 1 git config --global --add safe.directory D:/Noticias

cd /d "D:\Noticias"
if not exist ".git" (
    git init
    git branch -M main
)
git remote get-url origin >nul 2>nul
if errorlevel 1 (
    git remote add origin https://github.com/DanserAlvis/aeko-files.git
)
git branch -M main

echo.
echo [3/3] Subiendo esta noticia a GitHub...
git add "2026-12/fate-extra-record-demo-steam"
git commit -m "Agregar noticia: Fate/EXTRA Record demo Steam (2026-12)"
git push -u origin main
if errorlevel 1 (
    echo.
    echo [AVISO] Revisa si hubo conflicto o si no habia cambios nuevos para subir.
) else (
    echo.
    echo [OK] Todo se subio correctamente a GitHub
)

echo.
pause
