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

echo [1/4] Descargando o reparando imagenes...
call :descargar_si_vacio "imagenes\01-index-iii-touma.jpg" "https://i0.wp.com/elpalomitron.com/wp-content/uploads/2018/08/Fecha-de-estreno-y-tr%C3%A1iler-de-Toaru-Majutsu-no-Index-III-destacada-el-palomitron.jpg?resize=1000%2C600&ssl=1"
call :descargar_si_vacio "imagenes\02-touma-mikoto.jpg" "https://www.animenewsnetwork.com/thumbnails/crop1200x630gGB/cms/feature/140287/touma6.jpg"
call :descargar_si_vacio "imagenes\03-index-new-testament-vol1.jpg" "https://static.wikia.nocookie.net/to-aru-majutsu-no-index/images/a/a2/A_Certain_Magical_Index_NT_Light_Novel_v01_cover.jpg/revision/latest?cb=20230930132522"

echo.
echo [2/4] Verificando tamano de las imagenes:
for %%F in ("imagenes\01-index-iii-touma.jpg" "imagenes\02-touma-mikoto.jpg" "imagenes\03-index-new-testament-vol1.jpg") do (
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
    git commit -m "Publicar nota: Toaru Majutsu no Index - por que no vuelve (2026-12)"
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
