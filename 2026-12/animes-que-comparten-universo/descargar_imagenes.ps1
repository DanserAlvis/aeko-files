$ErrorActionPreference = "Stop"
$imgDir = Join-Path $PSScriptRoot "imagenes"
if (-not (Test-Path $imgDir)) {
    New-Item -ItemType Directory -Path $imgDir | Out-Null
}

$targets = @(
    @{
        Name  = "01-fire-force-soul-eater.jpg"
        Page  = "https://animeleko.com/en/fire-force-and-soul-eater-are-the-same-universe/"
        Force = $false
    },
    @{
        Name  = "02-burn-the-witch-bleach.jpg"
        Page  = "https://www.animenewsnetwork.com/this-week-in-anime/2020-10-06/.164933"
        Force = $false
    },
    @{
        Name  = "03-steins-gate-sciadv.jpg"
        Page  = "https://www.animenewsnetwork.com/feature/2026-10-21/steins-gate-and-beyond-the-complete-science-adventure-series-anime-timeline/.240948"
        Force = $false
    },
    @{
        Name  = "04-robotics-notes-steins-gate.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2018-08-01/robotics-notes-dash-sequel-game-slated-for-november-release-for-ps4-switch/.134938"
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
