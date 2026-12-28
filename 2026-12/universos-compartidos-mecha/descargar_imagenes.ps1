$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ImgDir = Join-Path $ScriptDir "imagenes"
if (-not (Test-Path $ImgDir)) {
    New-Item -ItemType Directory -Path $ImgDir | Out-Null
}

$Headers = @{
    "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"
    "Accept" = "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"
    "Accept-Language" = "es-CL,es;q=0.9,en;q=0.8"
}

function Normalize-Url {
    param([string]$Url, [string]$PageUrl)
    if ([string]::IsNullOrWhiteSpace($Url)) { return $null }
    $u = ($Url -replace '&amp;', '&').Trim()
    if ($u.StartsWith("//")) { return "https:" + $u }
    if ($u.StartsWith("/")) {
        $uri = [Uri]$PageUrl
        return $uri.Scheme + "://" + $uri.Host + $u
    }
    return $u
}

function Download-ValidImage {
    param(
        [string]$Url,
        [string]$OutFile,
        [string]$Referer = $null,
        [int]$MinBytes = 15000
    )
    try {
        $reqHeaders = @{}
        foreach ($k in $Headers.Keys) { $reqHeaders[$k] = $Headers[$k] }
        $reqHeaders["Accept"] = "image/avif,image/webp,image/apng,image/*,*/*;q=0.8"
        if ($Referer) { $reqHeaders["Referer"] = $Referer }

        Invoke-WebRequest -Uri $Url -OutFile $OutFile -Headers $reqHeaders -TimeoutSec 30 -UseBasicParsing
        if (Test-Path $OutFile) {
            $len = (Get-Item $OutFile).Length
            if ($len -ge $MinBytes) {
                Write-Host ("[OK] " + (Split-Path -Leaf $OutFile) + " (" + [math]::Round($len/1KB,1) + " KB)") -ForegroundColor Green
                return $true
            } else {
                Remove-Item $OutFile -Force
                Write-Host ("[SKIP <" + [math]::Round($MinBytes/1KB,0) + "KB] " + (Split-Path -Leaf $OutFile) + " (" + $len + " bytes)") -ForegroundColor Yellow
                return $false
            }
        }
    } catch {
        if (Test-Path $OutFile) { Remove-Item $OutFile -Force }
        Write-Host ("[ERR] " + (Split-Path -Leaf $OutFile) + ": " + $_.Exception.Message) -ForegroundColor Red
    }
    return $false
}

function Download-OgImage {
    param(
        [string]$PageUrl,
        [string]$OutFile
    )
    try {
        $resp = Invoke-WebRequest -Uri $PageUrl -Headers $Headers -TimeoutSec 30 -UseBasicParsing
        $lines = $resp.Content -split "\r?\n"
        $html = ($lines -join "`n")

        # 1) Intentar og:image (noticias, reseñas, notas de prensa y otros sitios)
        $m = [regex]::Match($html, '<meta[^>]+property=["'']og:image["''][^>]+content=["'']([^"'']+)["'']', 'IgnoreCase')
        if (-not $m.Success) {
            $m = [regex]::Match($html, '<meta[^>]+content=["'']([^"'']+)["''][^>]+property=["'']og:image["'']', 'IgnoreCase')
        }
        if ($m.Success) {
            $imgUrl = Normalize-Url $m.Groups[1].Value $PageUrl
            if (Download-ValidImage -Url $imgUrl -OutFile $OutFile -Referer $PageUrl -MinBytes 15000) {
                return $true
            }
        }

        # 2) Fallback para Enciclopedia de ANN: leer URLs literales dentro del HTML descargado
        $candidates = New-Object System.Collections.Generic.List[string]
        $attrMatches = [regex]::Matches($html, '(?:data-src|src|href)=["'']([^"'']*encyc/[^"'']+?\.(?:jpg|jpeg|png|webp)(?:\?[^"'']*)?)["'']', 'IgnoreCase')
        foreach ($am in $attrMatches) {
            $u = Normalize-Url $am.Groups[1].Value $PageUrl
            if ($u -and (-not $candidates.Contains($u))) {
                $candidates.Add($u)
            }
        }

        # Priorizar URLs de mayor tamaño (sin fit200 / con max / con images/encyc)
        $ordered = New-Object System.Collections.Generic.List[string]
        foreach ($c in $candidates) {
            if ($c -match '/max\d+x\d+/' -or $c -match '/images/encyc/') { $ordered.Add($c) }
        }
        foreach ($c in $candidates) {
            if (-not $ordered.Contains($c)) { $ordered.Add($c) }
        }

        # Si el HTML trae una ruta de miniatura con fit\d+x\d+, agregar la variante de enlace directo que la misma página expone en <img>/<a data-src>
        foreach ($c in $ordered) {
            if (Download-ValidImage -Url $c -OutFile $OutFile -Referer $PageUrl -MinBytes 15000) {
                return $true
            }
        }
        foreach ($c in $ordered) {
            if (Download-ValidImage -Url $c -OutFile $OutFile -Referer $PageUrl -MinBytes 8000) {
                return $true
            }
        }

        Write-Host ("[NO OG/IMG] " + $PageUrl + " (candidatos en HTML: " + $ordered.Count + ")") -ForegroundColor Yellow
        return $false
    } catch {
        Write-Host ("[ERR PAGE] " + $PageUrl + ": " + $_.Exception.Message) -ForegroundColor Red
        return $false
    }
}

Write-Host "Descargando imagenes para Universos compartidos en el anime mecha..." -ForegroundColor Cyan

# Miniaturas oficiales de YouTube (16:9 limpias)
Download-ValidImage -Url "https://i.ytimg.com/vi/pD7eBqTy__E/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "01-gundam-hathaway-portada.jpg") | Out-Null
Download-ValidImage -Url "https://i.ytimg.com/vi/fGGTf044UPI/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "02-macross-frontier-lion.jpg") | Out-Null
Download-ValidImage -Url "https://i.ytimg.com/vi/URDuc5-ml_c/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "05-gunbuster-diebuster.jpg") | Out-Null
Download-ValidImage -Url "https://i.ytimg.com/vi/s6EgAeVGDKw/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "09-super-robot-wars-30.jpg") | Out-Null

# Artes oficiales desde Anime News Network (og:image + fallback leyendo URLs literales de Enciclopedia)
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=94" -OutFile (Join-Path $ImgDir "03-votoms-die-graue-hexe.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=6704" -OutFile (Join-Path $ImgDir "04-code-geass-lelouch.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=1170" -OutFile (Join-Path $ImgDir "06-gaogaigar.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=1188" -OutFile (Join-Path $ImgDir "07-byston-well-dunbine.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=1100" -OutFile (Join-Path $ImgDir "08-mazinger-z.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/review/aquarion/myth-of-emotions/anime-series/.223707" -OutFile (Join-Path $ImgDir "10-aquarion-myth-of-emotions.jpg") | Out-Null

Write-Host "Descarga finalizada." -ForegroundColor Cyan
