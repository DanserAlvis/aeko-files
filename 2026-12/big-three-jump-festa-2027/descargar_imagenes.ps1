$ErrorActionPreference = "Stop"
$imgDir = Join-Path $PSScriptRoot "imagenes"
if (-not (Test-Path $imgDir)) {
    New-Item -ItemType Directory -Path $imgDir | Out-Null
}

$targets = @(
    @{
        Name  = "01-one-piece-film-god-valley.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-20/one-piece-film-god-valley-opens-in-japan-on-august-6-2027/.245051"
        Force = $false
    },
    @{
        Name  = "02-naruto-shadow-rising.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-19/masashi-kishimoto-naruto-shadow-rising-manga-debuts-in-2027-in-weekly-shonen-jump/.245003"
        Force = $false
    },
    @{
        Name  = "03-bleach-dont-bleach-my-fist.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-20/ryohgo-narita-dont-bleach-my-fist-novel-in-bleach-franchise-gets-manga-in-spring-2027/.245047"
        Force = $false
    }
)

$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"

foreach ($t in $targets) {
    $outFile = Join-Path $imgDir $t.Name
    if (Test-Path $outFile) {
        if ($t.Force) {
            Remove-Item $outFile -Force
        } else {
            $existingSize = (Get-Item $outFile).Length
            if ($existingSize -ge 15000) {
                Write-Host "  [OK] Ya existe ($existingSize bytes): $($t.Name)" -ForegroundColor Green
                continue
            } else {
                Remove-Item $outFile -Force
            }
        }
    }

    Write-Host "  Descargando $($t.Name)..."
    try {
        $lines = curl.exe -sL --max-time 25 -A $ua $t.Page
        $html = ($lines -join "`n")

        $imgUrl = $null
        $m1 = [regex]::Match($html, '<meta[^>]+property=["'']og:image["''][^>]+content=["'']([^"'']+)["'']', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($m1.Success) {
            $imgUrl = $m1.Groups[1].Value
        } else {
            $m2 = [regex]::Match($html, '<meta[^>]+content=["'']([^"'']+)["''][^>]+property=["'']og:image["'']', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
            if ($m2.Success) {
                $imgUrl = $m2.Groups[1].Value
            }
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
