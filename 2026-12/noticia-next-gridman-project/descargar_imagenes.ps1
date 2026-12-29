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
    "Accept-Language" = "en-US,en;q=0.9"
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
        [string]$FileName,
        [switch]$Force
    )
    $OutFile = Join-Path $ImgDir $FileName
    if ((-not $Force) -and (Test-Path $OutFile) -and ((Get-Item $OutFile).Length -ge 15000)) {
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

    # Fallback para páginas de Anime News Network (encyc/, video/category/ y cms/news/)
    $annMatches = [regex]::Matches($html, '(?:data-src|src|href)=["'']([^"'']*(?:encyc/|video/category/|cms/news/)[^"'']+\.(?:jpg|jpeg|png|webp))["'']', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    $tried = @{}
    foreach ($em in $annMatches) {
        $rawUrl = [System.Net.WebUtility]::HtmlDecode($em.Groups[1].Value).Trim()
        if ($rawUrl.StartsWith("//")) { $rawUrl = "https:" + $rawUrl }
        elseif ($rawUrl.StartsWith("/")) { $rawUrl = "https://www.animenewsnetwork.com" + $rawUrl }
        if ($tried.ContainsKey($rawUrl)) { continue }
        $tried[$rawUrl] = $true
        if (Save-ValidImage -ImgUrl $rawUrl -OutFile $OutFile -RefererUrl $PageUrl -MinBytes 15000) {
            return $true
        }
    }
    foreach ($rawUrl in $tried.Keys) {
        if (Save-ValidImage -ImgUrl $rawUrl -OutFile $OutFile -RefererUrl $PageUrl -MinBytes 8000) {
            return $true
        }
    }

    Write-Host "[NO OG] $PageUrl" -ForegroundColor Yellow
    return $false
}

Write-Host "Descargando imagenes para NEXT GRIDMAN PROJECT..." -ForegroundColor White

# 1. Portada del anuncio (fuente distinta de Anime Corner)
$ok01 = Download-OgImage -PageUrl "https://myotakuworld.com/news/gridman-is-back-next-gridman-project-anime-lands-at-trif-studio" -FileName "01-next-gridman-pv-thumb.jpg" -Force
if (-not $ok01) {
    $ok01 = Download-OgImage -PageUrl "https://collabo-cafe.com/en/events/collabo/next-gridman-project-anime-2026/" -FileName "01-next-gridman-pv-thumb.jpg" -Force
}

# 2. Arte conceptual oficial en alta resolución (Anime Corner, 454 KB ya verificado)
$ok02 = Download-OgImage -PageUrl "https://animecorner.me/new-gridman-anime-announced/" -FileName "02-next-gridman-visual.jpg" -Force

# 3. Referencia distinta de la franquicia: Gridman Universe (2023) / SSSS.GRIDMAN (2018) en ANN Encyclopedia
$ok03 = Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=25050" -FileName "03-gridman-universe-referencia.jpg" -Force
if (-not $ok03) {
    $ok03 = Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=20369" -FileName "03-gridman-universe-referencia.jpg" -Force
}

Write-Host "Proceso finalizado." -ForegroundColor White
