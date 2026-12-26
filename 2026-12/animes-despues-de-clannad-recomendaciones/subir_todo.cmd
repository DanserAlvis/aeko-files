@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo ========================================================
echo  Subiendo noticia: Animes despues de Clannad (2026-12)
echo ========================================================
echo.

cd /d "%~dp0"
if not exist "imagenes" mkdir "imagenes"

echo [1/4] Descargando imagenes con curl.exe...
set "UA=Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36"
set "ACCEPT=Accept: image/avif,image/webp,image/apng,image/*,*/*;q=0.8"

set "IMG1=imagenes\01-summer-pockets.webp"
set "URL1=https://otakuusamagazine.com/wp-content/uploads/2024/06/summer01.webp"
if exist "%IMG1%" (
    for %%A in ("%IMG1%") do set "SZ=%%~zA"
    if !SZ! LSS 15000 (
        echo   Archivo invalido ^(!SZ! bytes^), reintentando: %IMG1%
        del /f /q "%IMG1%"
    )
)
if exist "%IMG1%" (
    echo   OK ^(ya existe y es valida^): %IMG1%
) else (
    echo   Descargando %IMG1%...
    curl.exe -L -f -sS -A "%UA%" -H "%ACCEPT%" -w "  HTTP: %%{http_code}\n" -o "%IMG1%" "%URL1%"
    if errorlevel 1 (
        echo   [ERROR] Fallo la descarga de %IMG1%
        if exist "%IMG1%" del /f /q "%IMG1%"
    ) else (
        if exist "%IMG1%" (
            for %%A in ("%IMG1%") do set "SZ=%%~zA"
            if !SZ! LSS 15000 (
                echo   [ERROR] Archivo demasiado pequeno ^(!SZ! bytes^): %IMG1%
                del /f /q "%IMG1%"
            )
        )
    )
)

set "IMG2=imagenes\02-violet-evergarden.jpg"
set "URL2=https://resize.cdn.otakumode.com/full/u/207c6bb468d74e9da1743b8ae814c28d.jpg"
if exist "%IMG2%" (
    for %%A in ("%IMG2%") do set "SZ=%%~zA"
    if !SZ! LSS 15000 (
        echo   Archivo invalido ^(!SZ! bytes^), reintentando: %IMG2%
        del /f /q "%IMG2%"
    )
)
if exist "%IMG2%" (
    echo   OK ^(ya existe y es valida^): %IMG2%
) else (
    echo   Descargando %IMG2%...
    curl.exe -L -f -sS -A "%UA%" -H "%ACCEPT%" -w "  HTTP: %%{http_code}\n" -o "%IMG2%" "%URL2%"
    if errorlevel 1 (
        echo   [ERROR] Fallo la descarga de %IMG2%
        if exist "%IMG2%" del /f /q "%IMG2%"
    ) else (
        if exist "%IMG2%" (
            for %%A in ("%IMG2%") do set "SZ=%%~zA"
            if !SZ! LSS 15000 (
                echo   [ERROR] Archivo demasiado pequeno ^(!SZ! bytes^): %IMG2%
                del /f /q "%IMG2%"
            )
        )
    )
)

set "IMG3=imagenes\03-anohana-visual.jpg"
set "URL3=https://m.media-amazon.com/images/S/pv-target-images/6b5f081672055c5edf3a7d5aa7125826e2c1f63b58199e402eb1aedc80a03df7.jpg"
if exist "%IMG3%" (
    for %%A in ("%IMG3%") do set "SZ=%%~zA"
    if !SZ! LSS 15000 (
        echo   Archivo invalido ^(!SZ! bytes^), reintentando: %IMG3%
        del /f /q "%IMG3%"
    )
)
if exist "%IMG3%" (
    echo   OK ^(ya existe y es valida^): %IMG3%
) else (
    echo   Descargando %IMG3%...
    curl.exe -L -f -sS -A "%UA%" -H "%ACCEPT%" -w "  HTTP: %%{http_code}\n" -o "%IMG3%" "%URL3%"
    if errorlevel 1 (
        echo   [ERROR] Fallo la descarga de %IMG3%
        if exist "%IMG3%" del /f /q "%IMG3%"
    ) else (
        if exist "%IMG3%" (
            for %%A in ("%IMG3%") do set "SZ=%%~zA"
            if !SZ! LSS 15000 (
                echo   [ERROR] Archivo demasiado pequeno ^(!SZ! bytes^): %IMG3%
                del /f /q "%IMG3%"
            )
        )
    )
)

echo.
echo [2/4] Verificando tamano de las imagenes:
for %%F in ("%IMG1%" "%IMG2%" "%IMG3%") do (
    if exist "%%~F" (
        echo   - %%~nxF : %%~zF bytes  [OK]
    ) else (
        echo   - %%~nxF : NO ENCONTRADA
    )
)

echo.
echo [3/4] Preparando Git y el repositorio...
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
echo [4/4] Subiendo esta noticia a GitHub...
git add "2026-12/animes-despues-de-clannad-recomendaciones"
git commit -m "Agregar noticia: Animes despues de Clannad (2026-12)"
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
