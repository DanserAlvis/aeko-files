@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

title Subir Noticia - Railgun F (2026-12)
cd /d "%~dp0"

set "REPO_DIR=D:\Noticias"
set "REPO_URL=https://github.com/DanserAlvis/aeko-files.git"

echo ========================================================
echo   PREPARANDO Y SUBIENDO: A Certain Scientific Railgun F
echo ========================================================
echo.

if not exist "imagenes" mkdir "imagenes"

echo [1/4] Descargando o reparando imagenes...
call :descargar_si_vacio "imagenes\01-railgun-f-teaser.jpg" "https://assets.anime.com/updates-media/news-hero/a-certain-scientific-railgun-f-season-4-title-teaser-efdefe7c290b53ec.jpg"
call :descargar_si_vacio "imagenes\02-cuarteto-railgun.webp" "https://furansujapon.com/wp-content/uploads/2026/12/railgun-saison-4-mikoto-kuroko-uiharu-saten.jpg.sakura.webp"
call :descargar_si_vacio "imagenes\03-mikoto-misaka.webp" "https://a.storyblok.com/f/178900/920x518/e4d5fd99df/a-certain-scientific-railgun.jpg/m/filters:quality(95)format(webp)"

echo.
echo [2/4] Verificando tamano de las imagenes:
for %%F in ("imagenes\01-railgun-f-teaser.jpg" "imagenes\02-cuarteto-railgun.webp" "imagenes\03-mikoto-misaka.webp") do (
    if exist "%%~F" (
        echo   - %%~nxF : %%~zF bytes
    ) else (
        echo   - %%~nxF : NO ENCONTRADA
    )
)

echo.
echo [3/4] Preparando Git y el repositorio...
where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git no esta instalado o no esta en el PATH.
    echo Descargalo desde https://git-scm.com/download/win
    goto :fin
)

git config --global --get-all safe.directory | findstr /I /X "D:/Noticias" >nul 2>&1
if errorlevel 1 (
    echo   Agregando D:/Noticias como carpeta segura en Git...
    git config --global --add safe.directory D:/Noticias
)

if not exist "%REPO_DIR%\.git" (
    echo   Inicializando repositorio en %REPO_DIR%...
    git -C "%REPO_DIR%" init
)

git -C "%REPO_DIR%" remote get-url origin >nul 2>&1
if errorlevel 1 (
    echo   Configurando remote origin...
    git -C "%REPO_DIR%" remote add origin "%REPO_URL%"
)

git -C "%REPO_DIR%" branch -M main >nul 2>&1

echo.
echo [4/4] Subiendo esta noticia a GitHub...
git add .
git diff --cached --quiet
if not errorlevel 1 (
    echo [INFO] No hay cambios nuevos en esta carpeta para confirmar.
) else (
    git commit -m "Publicar noticia: Toaru Kagaku no Railgun F (2026-12)"
)

git -C "%REPO_DIR%" push -u origin main
if errorlevel 1 (
    echo.
    echo [AVISO] No se pudo hacer push directo.
    echo Si el repositorio en GitHub ya tiene archivos ^(por ejemplo README.md^), ejecuta una vez:
    echo   git -C "D:\Noticias" pull origin main --allow-unrelated-histories
    echo y vuelve a ejecutar este archivo.
) else (
    echo.
    echo [OK] Todo se subio correctamente a GitHub!
)

:fin
echo.
pause
exit /b 0

:descargar_si_vacio
set "ARCHIVO=%~1"
set "URL=%~2"
set "NECESITA=0"
if not exist "%ARCHIVO%" (
    set "NECESITA=1"
) else (
    for %%A in ("%ARCHIVO%") do (
        if %%~zA EQU 0 set "NECESITA=1"
    )
)
if "!NECESITA!"=="1" (
    echo   Descargando %ARCHIVO%...
    curl.exe -L -A "Mozilla/5.0" -sS "%URL%" -o "%ARCHIVO%"
    if errorlevel 1 (
        echo   [ERROR] Fallo la descarga de %ARCHIVO%
    )
) else (
    echo   OK ^(ya existe y no esta vacio^): %ARCHIVO%
)
exit /b 0
