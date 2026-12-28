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
        Name  = "03-paradise-kiss-yazawa.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2021-01-27/sentai-licenses-nana-tv-anime/.168862"
        Force = $false
    },
    @{
        Name  = "04-durarara-baccano.jpg"
        Page  = "https://www.youtube.com/watch?v=v8cqCapgcaQ"
        Force = $false
    },
    @{
        Name  = "05-steins-gate-sciadv.jpg"
        Page  = "https://www.animenewsnetwork.com/feature/2026-10-21/steins-gate-and-beyond-the-complete-science-adventure-series-anime-timeline/.240948"
        Force = $false
    },
    @{
        Name  = "06-clamp-tsubasa.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2026-06-14/clamp-xxxholic-rei-manga-teases-plan-for-final-battle/.238508"
        Force = $false
    },
    @{
        Name  = "07-dragon-ball-arale.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2016-11-22/dr-slump-character-arale-returns-to-dragon-ball-super/.109070"
        Force = $false
    },
    @{
        Name  = "08-toaru-railgun-index.jpg"
        Page  = "https://www.animenewsnetwork.com/daily-briefs/2026-12-25/a-certain-scientific-railgun-season-4-new-teaser-announces-title/.245230"
        Force = $false
    },
    @{
        Name  = "09-nasuverso-fate.jpg"
        Page  = "https://www.animenewsnetwork.com/feature/2024-12-18/fate-anime-where-to-start-and-what-worth-watching/.214626"
        Force = $false
    },
    @{
        Name  = "10-carole-tuesday-watanabe.jpg"
        Page  = "https://www.animenewsnetwork.com/this-week-in-anime/2019-09-05/.150741"
        Force = $true
    },
    @{
        Name  = "11-death-parade-death-note.jpg"
        Page  = "https://www.animenewsnetwork.com/review/death-parade/.86639"
        Force = $false
    },
    @{
        Name  = "12-weathering-with-you-shinkai.jpg"
        Page  = "https://www.youtube.com/watch?v=Q6iK6DjV_iE"
        Force = $false
    },
    @{
        Name  = "13-fairy-tail-mashima-heros.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2019-09-11/hiro-mashima-launches-heros-manga-mini-series-in-october/.150973"
        Force = $false
    },
    @{
        Name  = "14-full-metal-panic-amagi.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2014-08-20/amagi-brilliant-park-anime-1st-promo-streamed/.77792"
        Force = $false
    },
    @{
        Name  = "15-kaguya-sama-oshi-no-ko.jpg"
        Page  = "https://www.animenewsnetwork.com/news/2025-03-22/oshi-no-ko-anime-3rd-season-reveals-aqua-visual-video/.222695"
        Force = $false
    },
    @{
        Name  = "16-kimiaru-majikoi.jpg"
        Page  = "https://www.youtube.com/watch?v=6WO_tjnUblE"
        Force = $false
    },
    @{
        Name  = "17-princess-lover.jpg"
        Page  = "https://www.youtube.com/watch?v=uHs7QtrIcvw"
        Force = $false
    },
    @{
        Name  = "18-gunbuster-diebuster.jpg"
        Page  = "https://www.youtube.com/watch?v=URDuc5-ml_c"
        Force = $false
    },
    @{
        Name  = "19-nadesico-gekigangar.jpg"
        Page  = "https://www.animenewsnetwork.com/review/martian-successor-nadesico/blu-ray-complete-collection/.114355"
        Force = $false
    },
    @{
        Name  = "20-sao-accel-world.jpg"
        Page  = "https://www.youtube.com/watch?v=Le80O3zYr0U"
        Force = $false
    },
    @{
        Name  = "21-black-lagoon-jormungand.jpg"
        Page  = "https://www.youtube.com/watch?v=jubovSaFDec"
        Force = $false
    },
    @{
        Name  = "22-slayers-lost-universe.jpg"
        Page  = "https://www.youtube.com/watch?v=rQ53zdQn5bE"
        Force = $false
    },
    @{
        Name  = "23-tenchi-muyo-geminar.jpg"
        Page  = "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=10393"
        Force = $false
    },
    @{
        Name  = "24-negima-uq-holder.jpg"
        Page  = "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=19357"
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
