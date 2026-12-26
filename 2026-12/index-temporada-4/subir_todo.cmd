@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

title Subir Noticia - Index Temporada 4 (2026-12)
cd /d "%~dp0"

set "REPO_DIR=D:\Noticias"
set "REPO_URL=https://github.com/DanserAlvis/aeko-files.git"

echo ========================================================
echo   PREPARANDO Y SUBIENDO: Toaru Majutsu no Index (Nota)
echo ========================================================
echo.

if not exist "imagenes" mkdir "imagenes"

echo [1/4] Descargando o reparando imagenes ^(minimo 15 KB para evitar errores^)...
call :descargar_si_malo "imagenes\01-index-iii-touma.jpg" "https://resize.cdn.otakumode.com/ex/680.954/u/149e9055796c496e979544a26b02b2ad.jpg"
call :descargar_si_malo "imagenes\02-touma-mikoto.jpg" "https://www.animenewsnetwork.com/thumbnails/crop1200x630gGB/cms/feature/140287/touma6.jpg"
call :descargar_si_malo "imagenes\03-index-new-testament-vol1.jpg" "https://images.yenpress.com/imgs/9781975388430.jpg?w=408&h=612&type=books&s=3beac0fb58d37fb357bead2f1aae1730"

echo.
echo [2/4] Verificando tamano de las imagenes:
for %%F in ("imagenes\01-index-iii-touma.jpg" "imagenes\02-touma-mikoto.jpg" "imagenes\03-index-new-testament-vol1.jpg") do (
    if exist "%%~F" (
        if %%~zF LSS 15000 (
            echo   - %%~nxF : %%~zF bytes  [REVISAR - MUY PEQUENO]
        ) else (
            echo   - %%~nxF : %%~zF bytes  [OK]
        )
    ) else (
        echo   - %%~nxF : NO ENCONTRADA
    )
)

echo.
echo [3/4] Preparando Git y el repositorio...
where git >nul 2>&1
if errorlevel 1 (
    echo [ERROR] Git no esta instalado o no esta en el PATH.
    goto :fin
)

git config --global --get-all safe.directory | findstr /I /X "D:/Noticias" >nul 2>&1
if errorlevel 1 (
    git config --global --add safe.directory D:/Noticias
)

if not exist "%REPO_DIR%\.git" (
    git -C "%REPO_DIR%" init
)

git -C "%REPO_DIR%" remote get-url origin >nul 2>&1
if errorlevel 1 (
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
    git commit -m "Corregir imagenes: Toaru Majutsu no Index (2026-12)"
)

git -C "%REPO_DIR%" push -u origin main
if errorlevel 1 (
    echo.
    echo [AVISO] No se pudo hacer push directo. Revisa tu conexion o permisos de GitHub.
) else (
    echo.
    echo [OK] Todo se subio correctamente a GitHub!
)

:fin
echo.
pause
exit /b 0

:descargar_si_malo
set "ARCHIVO=%~1"
set "URL=%~2"
set "NECESITA=0"
if not exist "%ARCHIVO%" (
    set "NECESITA=1"
) else (
    for %%A in ("%ARCHIVO%") do (
        if %%~zA LSS 15000 set "NECESITA=1"
    )
)
if "!NECESITA!"=="1" (
    echo   Descargando %ARCHIVO%...
    curl.exe -L -f -A "Mozilla/5.0" -sS "%URL%" -o "%ARCHIVO%"
    if errorlevel 1 (
        echo   [ERROR] Fallo la descarga de %ARCHIVO%
        if exist "%ARCHIVO%" del /q "%ARCHIVO%"
    )
) else (
    echo   OK ^(ya existe y es valida^): %ARCHIVO%
)
exit /b 0
