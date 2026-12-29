$ErrorActionPreference = "Continue"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ImgDir = Join-Path $ScriptDir "imagenes"
if (-not (Test-Path $ImgDir)) {
    New-Item -ItemType Directory -Path $ImgDir -Force | Out-Null
}

$Headers = @{
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
    "Accept" = "text/html,application/xhtml+xml,application/xml;q=0.9,image/webp,*/*;q=0.8"
    "Accept-Language" = "es-CL,es;q=0.9,en;q=0.8"
}

function Save-ValidImage {
    param(
        [string]$ImgUrl,
        [string]$OutFile,
        [string]$RefererUrl,
        [int]$MinBytes = 15000
    )
    try {
        $reqHeaders = @{
            "User-Agent" = $Headers["User-Agent"]
            "Accept" = "image/avif,image/webp,image/apng,image/*,*/*;q=0.8"
        }
        if ($RefererUrl) { $reqHeaders["Referer"] = $RefererUrl }
        Invoke-WebRequest -Uri $ImgUrl -OutFile $OutFile -Headers $reqHeaders -TimeoutSec 25 -UseBasicParsing -ErrorAction Stop
        if ((Test-Path $OutFile) -and ((Get-Item $OutFile).Length -ge $MinBytes)) {
            $kb = [math]::Round((Get-Item $OutFile).Length / 1KB, 1)
            Write-Host "[OK] $(Split-Path -Leaf $OutFile) ($kb KB)" -ForegroundColor Green
            return $true
        }
        if (Test-Path $OutFile) { Remove-Item $OutFile -Force -ErrorAction SilentlyContinue }
    } catch {
        if (Test-Path $OutFile) { Remove-Item $OutFile -Force -ErrorAction SilentlyContinue }
    }
    return $false
}

function Download-OgImage {
    param(
        [string]$PageUrl,
        [string]$FileName
    )
    $OutFile = Join-Path $ImgDir $FileName
    if ((Test-Path $OutFile) -and ((Get-Item $OutFile).Length -ge 15000)) {
        Write-Host "[SKIP] $FileName ya existe" -ForegroundColor Cyan
        return $true
    }

    $html = ""
    try {
        $resp = Invoke-WebRequest -Uri $PageUrl -Headers $Headers -TimeoutSec 25 -UseBasicParsing -ErrorAction Stop
        $html = ($resp.Content -join "`n")
    } catch {
        Write-Host "[ERR] No se pudo abrir $PageUrl" -ForegroundColor Red
        return $false
    }

    $ogPatterns = @(
        '<meta[^>]+property=["'']og:image["''][^>]+content=["'']([^"'']+)["'']',
        '<meta[^>]+content=["'']([^"'']+)["''][^>]+property=["'']og:image["'']',
        '<meta[^>]+name=["'']twitter:image["''][^>]+content=["'']([^"'']+)["'']'
    )
    foreach ($pat in $ogPatterns) {
        $m = [regex]::Match($html, $pat, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($m.Success) {
            $candidate = [System.Net.WebUtility]::HtmlDecode($m.Groups[1].Value).Trim()
            if ($candidate.StartsWith("//")) { $candidate = "https:" + $candidate }
            if (Save-ValidImage -ImgUrl $candidate -OutFile $OutFile -RefererUrl $PageUrl -MinBytes 15000) {
                return $true
            }
        }
    }

    Write-Host "[NO OG] $PageUrl" -ForegroundColor Yellow
    return $false
}

Write-Host "Descargando imagenes para Estrenos Anime Enero 2027..." -ForegroundColor White

$ok01 = Download-OgImage -PageUrl "https://gundam.mx/noticias/seed-freedom-zero-fecha-estreno/" -FileName "01-gundam-seed-freedom-zero.jpg"
if (-not $ok01) {
    $ok01 = Download-OgImage -PageUrl "https://www.crunchyroll.com/es/news/latest/2026/11/29/mobile-suit-gundam-seed-freedom-zero-anime-trailer-imagen" -FileName "01-gundam-seed-freedom-zero.jpg"
}

$ok02 = Download-OgImage -PageUrl "https://www.infobae.com/entretenimiento/2026/12/25/one-punch-man-vuelve-el-9-de-enero-con-su-temporada-3-parte-2-en-netflix-disney-hulu-y-crunchyroll/" -FileName "02-one-punch-man-s3-part2.jpg"
if (-not $ok02) {
    $ok02 = Download-OgImage -PageUrl "https://vandal.elespanol.com/random/confirmado-one-punch-man-prepara-un-estreno-masivo-para-los-nuevos-episodios-de-la-temporada-3-y-busca-el-exito/45499.html" -FileName "02-one-punch-man-s3-part2.jpg"
}

$ok03 = Download-OgImage -PageUrl "https://comicbook.com/anime/list/top-10-new-winter-2027-anime-to-watch-where-to-find-them/" -FileName "03-crunchyroll-invierno-2027.jpg"
if (-not $ok03) {
    $ok03 = Download-OgImage -PageUrl "https://www.crunchyroll.com/es/news/seasonal-lineup/2026/12/15/invierno-2027-anime-crunchyroll" -FileName "03-crunchyroll-invierno-2027.jpg"
}

$ok04 = Download-OgImage -PageUrl "https://energeek.cl/2026/12/gen-hoshino-tomoo-quruli-hitsujibungaku-anime-invierno-2027/" -FileName "04-hirayasumi-enero-2027.jpg"
if (-not $ok04) {
    $ok04 = Download-OgImage -PageUrl "https://news.hidive.com/2026/12/17/watch-winter-2027-simulcasts-right-here-on-hidive" -FileName "04-hirayasumi-enero-2027.jpg"
}

Write-Host "Proceso finalizado." -ForegroundColor White
