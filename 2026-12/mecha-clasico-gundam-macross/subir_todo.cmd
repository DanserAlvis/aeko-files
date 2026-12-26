@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

title Subir Noticia - Mecha Clasico Gundam y Macross (2026-12)
cd /d "%~dp0"

set "REPO_DIR=D:\Noticias"
set "REPO_URL=https://github.com/DanserAlvis/aeko-files.git"

echo ========================================================
echo   PREPARANDO Y SUBIENDO: Mecha clasico (Gundam / Macross)
echo ========================================================
echo.

if not exist "imagenes" mkdir "imagenes"

echo [1/4] Descargando o reparando imagenes ^(minimo 15 KB^)...

set "IMG1=imagenes\01-gundam-00.jpg"
set "URL1=https://gundam-official.com/media/GD_00v_i00002_f3bd7e67d5/GD_00v_i00002_f3bd7e67d5.jpg"
if exist "%IMG1%" (
    for %%A in ("%IMG1%") do if %%~zA LSS 15000 del /q "%IMG1%"
)
if not exist "%IMG1%" (
    echo   Descargando %IMG1%...
    curl.exe -L -f -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36" -H "Accept: image/avif,image/webp,image/apng,image/*,*/*;q=0.8" -sS -w "  HTTP: %%{http_code}\n" "%URL1%" -o "%IMG1%"
    if errorlevel 1 (
        echo   [ERROR] Fallo la descarga de %IMG1%
        if exist "%IMG1%" del /q "%IMG1%"
    )
) else (
    echo   OK ^(ya existe y es valida^): %IMG1%
)

set "IMG2=imagenes\02-macross-frontier.png"
set "URL2=https://cdn.theouterhaven.net/wp-content/uploads/2021/08/Macross-Delta-Key-Visual.png"
if exist "%IMG2%" (
    for %%A in ("%IMG2%") do if %%~zA LSS 15000 del /q "%IMG2%"
)
if not exist "%IMG2%" (
    echo   Descargando %IMG2%...
    curl.exe -L -f -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36" -H "Accept: image/avif,image/webp,image/apng,image/*,*/*;q=0.8" -sS -w "  HTTP: %%{http_code}\n" "%URL2%" -o "%IMG2%"
    if errorlevel 1 (
        echo   [ERROR] Fallo la descarga de %IMG2%
        if exist "%IMG2%" del /q "%IMG2%"
    )
) else (
    echo   OK ^(ya existe y es valida^): %IMG2%
)

set "IMG3=imagenes\03-gundam-build-series.jpg"
set "URL3=https://gundam-official.com/media/top_9ba56d9e6c/top_9ba56d9e6c.jpg"
if exist "%IMG3%" (
    for %%A in ("%IMG3%") do if %%~zA LSS 15000 del /q "%IMG3%"
)
if not exist "%IMG3%" (
    echo   Descargando %IMG3%...
    curl.exe -L -f -A "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36" -H "Accept: image/avif,image/webp,image/apng,image/*,*/*;q=0.8" -sS -w "  HTTP: %%{http_code}\n" "%URL3%" -o "%IMG3%"
    if errorlevel 1 (
        echo   [ERROR] Fallo la descarga de %IMG3%
        if exist "%IMG3%" del /q "%IMG3%"
    )
) else (
    echo   OK ^(ya existe y es valida^): %IMG3%
)

echo.
echo [2/4] Verificando tamano de las imagenes:
for %%F in ("%IMG1%" "%IMG2%" "%IMG3%") do (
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
    pause
    exit /b 1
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
    git commit -m "Publicar nota: Mecha clasico, Gundam y Macross (2026-12)"
)

git -C "%REPO_DIR%" push -u origin main
if errorlevel 1 (
    echo.
    echo [AVISO] No se pudo hacer push directo. Revisa tu conexion o permisos de GitHub.
) else (
    echo.
    echo [OK] Todo se subio correctamente a GitHub!
)

echo.
pause
exit /b 0
