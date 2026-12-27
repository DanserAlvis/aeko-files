@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ========================================================
echo  Subiendo noticia: Fate/EXTRA Record - Demo Steam (2026-12)
echo ========================================================
echo.

cd /d "%~dp0"
if not exist "imagenes" mkdir "imagenes"

echo [1/4] Verificando imagenes locales en .\imagenes\...
echo   (Si aun no estan descargadas, usa el bloque PowerShell o revisa fuentes_imagenes.md:)
echo     - imagenes\01-fate-extra-record-demo.jpg
echo     - imagenes\02-fate-extra-record-preorder.jpg
echo     - imagenes\03-fate-extra-record-trailer.jpg
echo.

set "IMG1=imagenes\01-fate-extra-record-demo.jpg"
set "IMG2=imagenes\02-fate-extra-record-preorder.jpg"
set "IMG3=imagenes\03-fate-extra-record-trailer.jpg"

set "MISSING=0"
for %%F in ("%IMG1%" "%IMG2%" "%IMG3%") do (
    if exist "%%~F" (
        for %%A in ("%%~F") do set "SZ=%%~zA"
        if !SZ! LSS 15000 (
            echo   [ERROR] Archivo muy pequeno ^(!SZ! bytes^): %%~nxF
            del /f /q "%%~F"
            set "MISSING=1"
        ) else (
            echo   [OK] %%~nxF : !SZ! bytes
        )
    ) else (
        echo   [NO ENCONTRADA] %%~nxF
        set "MISSING=1"
    )
)

echo.
if "!MISSING!"=="1" (
    echo [AVISO] Faltan imagenes por colocar en .\imagenes\
    echo         Ejecuta el bloque PowerShell para descargarlas desde los trailers oficiales.
    echo         Continuando con Git para subir el resto de archivos...
)

echo.
echo [2/4] Preparando Git y el repositorio...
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
echo [3/4] Subiendo esta noticia a GitHub...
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
echo [4/4] Listo. Si una imagen no actualiza en Blogger, purga el cache de jsDelivr.
pause
