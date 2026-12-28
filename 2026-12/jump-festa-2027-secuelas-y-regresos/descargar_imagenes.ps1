$ErrorActionPreference = "Stop"
$imgDir = Join-Path $PSScriptRoot "imagenes"
if (-not (Test-Path $imgDir)) {
    New-Item -ItemType Directory -Path $imgDir | Out-Null
}

$targets = @(
    @{
        Name  = "01-jujutsu-kaisen-s4.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-19/jujutsu-kaisen-season-4-the-culling-game-part-2-anime-reveals-more-cast-october-2027-debut-in-video/.245001"
        Force = $false
    },
    @{
        Name  = "02-chainsaw-man-assassins-arc.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-19/chainsaw-man-assassins-arc-anime-reveals-summer-2027-debut-more-cast-in-teaser-trailer/.245035"
        Force = $false
    },
    @{
        Name  = "03-dandadan-s3-film.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-19/dan-da-dan-reveals-july-2027-debut-for-season-3-anime-film-adapting-zuma-arc-debuting-in-2028/.245004"
        Force = $false
    },
    @{
        Name  = "04-spy-x-family-s4-film.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-20/spy-family-anime-reveals-season-4-october-2027-debut-2nd-anime-film-winter-2027-release/.245041"
        Force = $false
    },
    @{
        Name  = "05-haikyu-vs-little-giant.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-19/2nd-haikyu-anime-sequel-film-new-video-reveals-june-4-opening/.245034"
        Force = $false
    },
    @{
        Name  = "06-reborn-new-anime.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-19/akira-amano-reborn-manga-gets-new-anime-project/.245032"
        Force = $false
    },
    @{
        Name  = "07-world-trigger-reboot.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-12-19/world-trigger-1st-season-reboot-project-anime-debuts-in-october-2027/.244998"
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
