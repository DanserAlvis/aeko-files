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

for /f "delims=" %%i in ('git rev-parse --show-toplevel 2^>nul') do set "REPO_ROOT=%%i"
if "%REPO_ROOT%"=="" (
    echo [ERROR] Esta carpeta no esta dentro de un repositorio Git.
    pause
    exit /b 1
)

cd /d "%REPO_ROOT%"

echo.
echo [3/4] Agregando cambios y haciendo commit...
git add "2026-12/noticia-uma-musume-maurice-sorpresa-ano-nuevo-2027"
git diff --cached --quiet
if errorlevel 1 (
    git commit -m "Agrega noticia: Uma Musume Pretty Derby lanzamiento sorpresa de Maurice"
) else (
    echo [INFO] No hay cambios nuevos para commitear.
)

echo.
echo [4/4] Subiendo a GitHub...
git push -u origin main

echo.
pause
