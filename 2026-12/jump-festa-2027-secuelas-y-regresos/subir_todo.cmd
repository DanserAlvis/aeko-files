@echo off
chcp 65001 >nul
setlocal
cd /d "%~dp0"

echo ========================================================
echo   Publicando: jump-festa-2027-secuelas-y-regresos
echo ========================================================
echo.

echo [1/3] Descargando imagenes oficiales...
powershell -NoProfile -ExecutionPolicy Bypass -File "descargar_imagenes.ps1"
echo.

echo [2/3] Preparando Git y el repositorio...
where git >nul 2>&1
if errorlevel 1 (
  echo [ERROR] Git no esta instalado o no esta en el PATH.
  pause
  exit /b 1
)

git config --global --add safe.directory D:/Noticias
cd /d D:\Noticias

git remote get-url origin >nul 2>&1
if errorlevel 1 (
  git remote add origin https://github.com/DanserAlvis/aeko-files.git
) else (
  git remote set-url origin https://github.com/DanserAlvis/aeko-files.git
)
git branch -M main
echo.

echo [3/3] Subiendo esta noticia a GitHub...
git add "2026-12/jump-festa-2027-secuelas-y-regresos"
git commit -m "Noticia: bombazos de secuelas y regresos en Jump Festa 2027"
git push -u origin main
if errorlevel 1 (
  echo.
  echo [AVISO] No se pudo completar el push. Revisa tu conexion o credenciales de GitHub.
  pause
  exit /b 1
)

echo.
echo [OK] Todo se subio correctamente a GitHub
echo.
pause
