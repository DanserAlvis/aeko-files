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
        $errMsg = $_.Exception.Message
        if (Test-Path $OutFile) { Remove-Item $OutFile -Force -ErrorAction SilentlyContinue }
        Write-Host "[IWR ERR] $errMsg" -ForegroundColor DarkYellow
    }

    $curlCmd = Get-Command curl.exe -ErrorAction SilentlyContinue
    if ($curlCmd) {
        try {
            $curlArgs = @("-L", "-sS", "--max-time", "25", "-A", $Headers["User-Agent"], "-o", $OutFile)
            if ($RefererUrl) { $curlArgs += @("-e", $RefererUrl) }
            $curlArgs += $ImgUrl
            & curl.exe @curlArgs | Out-Null
            if ((Test-Path $OutFile) -and ((Get-Item $OutFile).Length -ge $MinBytes)) {
                $headBytes = [System.IO.File]::ReadAllBytes($OutFile)
                $headText = ""
                if ($headBytes.Length -gt 0) {
                    $take = [Math]::Min(64, $headBytes.Length)
                    $headText = [System.Text.Encoding]::ASCII.GetString($headBytes, 0, $take).TrimStart()
                }
                if ($headText -match '^<(!DOCTYPE|html|head|script)') {
                    Remove-Item $OutFile -Force -ErrorAction SilentlyContinue
                    Write-Host "[CURL] El servidor devolvio HTML (posible bloqueo Cloudflare)" -ForegroundColor DarkYellow
                } else {
                    $kb = [math]::Round((Get-Item $OutFile).Length / 1KB, 1)
                    Write-Host "[OK/curl] $(Split-Path -Leaf $OutFile) ($kb KB)" -ForegroundColor Green
                    return $true
                }
            } else {
                if (Test-Path $OutFile) { Remove-Item $OutFile -Force -ErrorAction SilentlyContinue }
            }
        } catch {
            if (Test-Path $OutFile) { Remove-Item $OutFile -Force -ErrorAction SilentlyContinue }
        }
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
        Write-Host "[ERR] No se pudo abrir $PageUrl ($($_.Exception.Message))" -ForegroundColor Red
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

function Prompt-ManualImageUrl {
    param(
        [string]$FileName
    )
    $OutFile = Join-Path $ImgDir $FileName
    while ($true) {
        Write-Host ""
        Write-Host "[MANUAL] Fallo la descarga automatica de: $FileName" -ForegroundColor Yellow
        $inputVal = Read-Host "Pega URL (imagen o web) o arrastra un archivo local aqui (Enter para omitir)"
        if ([string]::IsNullOrWhiteSpace($inputVal)) {
            Write-Host "[OMITIDO] Se continuara sin $FileName" -ForegroundColor DarkGray
            return $false
        }
        $inputVal = $inputVal.Trim().Trim('"').Trim("'")

        if (Test-Path -LiteralPath $inputVal -PathType Leaf) {
            try {
                Copy-Item -LiteralPath $inputVal -Destination $OutFile -Force -ErrorAction Stop
                $kb = [math]::Round((Get-Item $OutFile).Length / 1KB, 1)
                Write-Host "[OK/LOCAL] Copiado como $FileName ($kb KB)" -ForegroundColor Green
                return $true
            } catch {
                Write-Host "[ERR] No se pudo copiar el archivo local: $($_.Exception.Message)" -ForegroundColor Red
                continue
            }
        }

        if (-not ($inputVal -match '^https?://')) {
            Write-Host "[AVISO] Ingresa una URL http(s):// valida o una ruta de archivo local existente." -ForegroundColor Red
            continue
        }

        $originRef = $inputVal
        try {
            $u = [System.Uri]$inputVal
            $originRef = "$($u.Scheme)://$($u.Host)/"
        } catch {}

        if (Save-ValidImage -ImgUrl $inputVal -OutFile $OutFile -RefererUrl $originRef -MinBytes 5000) {
            return $true
        }

        if (-not ($inputVal -match '\.(jpg|jpeg|png|webp|avif)(\?.*)?$')) {
            Write-Host "[INFO] Buscando og:image en la pagina..." -ForegroundColor Cyan
            if (Download-OgImage -PageUrl $inputVal -FileName $FileName) {
                return $true
            }
        } else {
            Write-Host "[AVISO] El sitio bloqueo la descarga directa de esa imagen. Puedes guardarla en tu PC y arrastrar el archivo aqui." -ForegroundColor Yellow
            continue
        }

        Write-Host "[ERR] No se pudo obtener una imagen valida. Prueba otra URL, arrastra el archivo local o presiona Enter para omitir." -ForegroundColor Red
    }
}

Write-Host "Descargando imagenes para Demon Slayer IA..." -ForegroundColor White

$ok01 = Download-OgImage -PageUrl "https://www.cinemascomics.com/sony-fulmina-pelicula-demon-slayer-con-ia/" -FileName "01-demon-slayer-ia-sony.jpg"
if (-not $ok01) {
    $ok01 = Download-OgImage -PageUrl "https://www.sdpnoticias.com/geek/sony-bloquea-pelicula-de-demon-slayer-creada-por-un-fan-con-ia/" -FileName "01-demon-slayer-ia-sony.jpg"
}
if (-not $ok01) {
    $ok01 = Prompt-ManualImageUrl -FileName "01-demon-slayer-ia-sony.jpg"
}

$ok02 = Download-OgImage -PageUrl "https://vandal.elespanol.com/random/confirmado-sony-destruye-la-pelicula-final-de-kimetsu-no-yaiba-hecha-por-ia-y-mantiene-en-secreto-la-secuela-oficial/45518.html" -FileName "02-demon-slayer-infinity-castle.jpg"
if (-not $ok02) {
    $ok02 = Download-OgImage -PageUrl "https://www.comingsoon.net/movies/news/2252842-sony-takes-down-ai-generated-demon-slayer-fan-film" -FileName "02-demon-slayer-infinity-castle.jpg"
}
if (-not $ok02) {
    $ok02 = Prompt-ManualImageUrl -FileName "02-demon-slayer-infinity-castle.jpg"
}

$ok03 = Download-OgImage -PageUrl "https://www.hindustantimes.com/entertainment/others/demon-slayer-makers-pull-down-fanmade-ai-sunrise-countdown-film-after-it-goes-viral-101798597155431.html" -FileName "03-naruto-black-clover-debate.jpg"
if (-not $ok03) {
    $ok03 = Download-OgImage -PageUrl "https://www.aninews.in/news/entertainment/hollywood/8216demon-slayer8217-makers-take-down-ai-generated-fan-movie-featuring-sunrise-countdown8221-arc20261229205548/" -FileName "03-naruto-black-clover-debate.jpg"
}
if (-not $ok03) {
    $ok03 = Prompt-ManualImageUrl -FileName "03-naruto-black-clover-debate.jpg"
}

Write-Host ""
Write-Host "Proceso finalizado." -ForegroundColor White
