$ErrorActionPreference = "Stop"
$imgDir = Join-Path $PSScriptRoot "imagenes"
if (-not (Test-Path $imgDir)) {
    New-Item -ItemType Directory -Path $imgDir | Out-Null
}

$targets = @(
    @{
        Name = "01-spirit-circle-trailer-oficial.jpg"
        Page = "https://www.youtube.com/watch?v=PxtqrgRAHc0"
    },
    @{
        Name = "02-spirit-circle-animecorner.jpg"
        Page = "https://animecorner.me/spirit-circle-anime-reveals-new-trailer-visual-and-cast-will-have-3-hour-premiere-of-first-7-episodes-on-december-27/"
    },
    @{
        Name = "03-spirit-circle-ann.jpg"
        Page = "https://www.animenewsnetwork.com/news/2026-12-08/spirit-circle-tv-anime-2nd-trailer-reveals-more-cast-and-staff-december-27-debut/.244585"
    }
)

$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"

foreach ($t in $targets) {
    $outFile = Join-Path $imgDir $t.Name
    if (Test-Path $outFile) {
        $existingSize = (Get-Item $outFile).Length
        if ($existingSize -ge 15000) {
            Write-Host "  [OK] Ya existe ($existingSize bytes): $($t.Name)" -ForegroundColor Green
            continue
        } else {
            Remove-Item $outFile -Force
        }
    }

    Write-Host "  Descargando $($t.Name)..."
    try {
        $html = curl.exe -sL --max-time 25 -A $ua $t.Page
        $imgUrl = $null
        if ($html -match '<meta[^>]+property=["'']og:image["''][^>]+content=["'']([^"'']+)["'']') {
            $imgUrl = $matches[1]
        } elseif ($html -match '<meta[^>]+content=["'']([^"'']+)["''][^>]+property=["'']og:image["'']') {
            $imgUrl = $matches[1]
        }

        if (-not $imgUrl) {
            Write-Host "  [ERROR] No se encontro og:image en $($t.Page)" -ForegroundColor Red
            continue
        }

        $imgUrl = $imgUrl -replace "&amp;", "&"
        $httpCode = curl.exe -sL --max-time 30 -A $ua -w "%{http_code}" -o $outFile $imgUrl
        Write-Host "  HTTP: $httpCode"

        if ((Test-Path $outFile) -and (Get-Item $outFile).Length -ge 15000) {
            $size = (Get-Item $outFile).Length
            Write-Host "  [OK] Guardado ($size bytes): $($t.Name)" -ForegroundColor Green
        } else {
            if (Test-Path $outFile) { Remove-Item $outFile -Force }
            Write-Host "  [ERROR] Archivo invalido o muy pequeno: $($t.Name)" -ForegroundColor Red
        }
    } catch {
        if (Test-Path $outFile) { Remove-Item $outFile -Force }
        Write-Host "  [ERROR] Fallo la descarga de $($t.Name): $($_.Exception.Message)" -ForegroundColor Red
    }
}
