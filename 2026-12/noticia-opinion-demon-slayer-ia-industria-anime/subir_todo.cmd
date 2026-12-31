@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

echo [1/4] Descargando imagenes...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0descargar_imagenes.ps1"
echo.

cd /d "D:\Noticias"
echo [2/4] Verificando Git...
if not exist ".git" (
    git init
    git branch -M main
    git remote add origin https://github.com/DanserAlvis/aeko-files.git
)

echo.
echo [3/4] Agregando cambios y haciendo commit...
git add -A "2026-12/noticia-opinion-demon-slayer-ia-industria-anime"
git diff --cached --quiet
if errorlevel 1 (
    git commit -m "Agrega noticia y opinion: Demon Slayer IA y futuro del anime"
) else (
    echo [INFO] No hay cambios nuevos para commitear.
)

echo.
echo [4/4] Subiendo a GitHub...
git push -u origin main

echo.
pause
