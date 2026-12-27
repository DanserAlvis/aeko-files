$ErrorActionPreference = "Stop"
$imgDir = Join-Path $PSScriptRoot "imagenes"
if (-not (Test-Path $imgDir)) {
    New-Item -ItemType Directory -Path $imgDir | Out-Null
}

$targets = @(
    @{
        Name = "01-asterisk-chivalry-comparacion.jpg"
        Page = "https://honeysanime.com/deja-vu-the-asterisk-war-and-chivalry-of-a-failed-knight-are-too-similar/"
    },
    @{
        Name = "02-chivalry-ann.jpg"
        Page = "https://www.animenewsnetwork.com/preview-guide/2015/fall/chivalry-of-a-failed-knight/.93759"
    },
    @{
        Name = "03-parasyte-tokyo-ghoul.jpg"
        Page = "https://honeysanime.com/6-manga-like-kiseijuu-recommendations/"
    },
    @{
        Name = "04-tbate-mushoku-tensei.jpg"
        Page = "https://www.animesenpai.net/6-ways-the-beginning-after-the-end-is-different-from-mushoku-tensei-and-5-ways-theyre-similar/"
    },
    @{
        Name = "05-orange-ao-haru-ride.jpg"
        Page = "https://discover.hubpages.com/entertainment/animes-like-orange"
    },
    @{
        Name = "06-sao-hack-sign.jpg"
        Page = "https://automaton-media.com/en/news/hack-is-hack-and-sao-is-sao-looking-back-on-what-the-creators-of-both-series-had-to-say-about-years-of-copycat-accusations/"
    },
    @{
        Name = "07-black-clover-naruto.jpg"
        Page = "https://comicbook.com/anime/feature/black-clover-quietly-solves-narutos-biggest-ending-problem/"
    },
    @{
        Name = "08-franxx-evangelion.jpg"
        Page = "https://www.youtube.com/watch?v=m8jaSWK0zkk"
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
