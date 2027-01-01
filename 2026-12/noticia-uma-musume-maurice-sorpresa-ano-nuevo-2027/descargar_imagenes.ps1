# Descarga de imagenes para: Uma Musume Pretty Derby - Maurice (Ano Nuevo 2027)
$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ImgDir = Join-Path $ScriptDir "imagenes"
if (-not (Test-Path $ImgDir)) {
    New-Item -ItemType Directory -Path $ImgDir | Out-Null
}

$UserAgent = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"

function Test-IsHtmlBytes {
    param([byte[]]$Bytes)
    if ($null -eq $Bytes -or $Bytes.Length -lt 16) { return $true }
    $head = [System.Text.Encoding]::ASCII.GetString($Bytes, 0, [Math]::Min(256, $Bytes.Length)).TrimStart().ToLower()
    return ($head.StartsWith("<!doctype") -or $head.StartsWith("<html") -or $head.Contains("<head") -or $head.Contains("cloudflare"))
}

function Save-BytesIfImage {
    param([byte[]]$Bytes, [string]$OutFile)
    if ($null -eq $Bytes -or $Bytes.Length -lt 5000) { return $false }
    if (Test-IsHtmlBytes -Bytes $Bytes) { return $false }
    [System.IO.File]::WriteAllBytes($OutFile, $Bytes)
    return $true
}

function Download-RawUrl {
    param([string]$Url, [string]$OutFile)
    try {
        $resp = Invoke-WebRequest -Uri $Url -UserAgent $UserAgent -Headers @{ "Accept" = "image/avif,image/webp,image/apng,image/*,*/*;q=0.8" } -UseBasicParsing -TimeoutSec 25
        if ($resp.RawContentStream) {
            $ms = New-Object System.IO.MemoryStream
            $resp.RawContentStream.Position = 0
            $resp.RawContentStream.CopyTo($ms)
            $bytes = $ms.ToArray()
            if (Save-BytesIfImage -Bytes $bytes -OutFile $OutFile) { return $true }
        }
    } catch {
        # Fallback con curl.exe si Invoke-WebRequest falla (Cloudflare / TLS / HTTP2)
    }

    if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
        $tmpFile = "$OutFile.tmp"
        if (Test-Path $tmpFile) { Remove-Item $tmpFile -Force }
        & curl.exe -sSL -A $UserAgent -H "Accept: image/avif,image/webp,image/*,*/*;q=0.8" --max-time 25 -o $tmpFile $Url | Out-Null
        if (Test-Path $tmpFile) {
            $bytes = [System.IO.File]::ReadAllBytes($tmpFile)
            Remove-Item $tmpFile -Force
            if (Save-BytesIfImage -Bytes $bytes -OutFile $OutFile) { return $true }
        }
    }
    return $false
}

function Get-HtmlText {
    param([string]$Url)
    try {
        $resp = Invoke-WebRequest -Uri $Url -UserAgent $UserAgent -UseBasicParsing -TimeoutSec 25
        if ($resp.Content -and $resp.Content.Length -gt 200) { return $resp.Content }
    } catch { }

    if (Get-Command curl.exe -ErrorAction SilentlyContinue) {
        $html = (& curl.exe -sSL -A $UserAgent --max-time 25 $Url) -join "`n"
        if ($html -and $html.Length -gt 200) { return $html }
    }
    return $null
}

function Download-OgImage {
    param([string]$PageUrl, [string]$OutFile)
    $html = Get-HtmlText -Url $PageUrl
    if (-not $html) {
        Write-Host "[ERR] No se pudo abrir $PageUrl" -ForegroundColor Red
        return $false
    }

    $patterns = @(
        '<meta[^>]+property=["'']og:image["''][^>]+content=["'']([^"'']+)["'']',
        '<meta[^>]+content=["'']([^"'']+)["''][^>]+property=["'']og:image["'']',
        '<meta[^>]+name=["'']twitter:image["''][^>]+content=["'']([^"'']+)["'']',
        '<meta[^>]+content=["'']([^"'']+)["''][^>]+name=["'']twitter:image["'']'
    )

    $imgUrl = $null
    foreach ($p in $patterns) {
        $m = [regex]::Match($html, $p, [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if ($m.Success) {
            $candidate = [System.Net.WebUtility]::HtmlDecode($m.Groups[1].Value.Trim())
            if ($candidate -notmatch 'encyc/|video/category/|cms/news/') {
                $imgUrl = $candidate
                break
            }
        }
    }

    if (-not $imgUrl) {
        Write-Host "[NO OG] $PageUrl" -ForegroundColor Yellow
        return $false
    }

    if ($imgUrl.StartsWith("//")) { $imgUrl = "https:$imgUrl" }
    elseif ($imgUrl.StartsWith("/")) {
        $uri = [Uri]$PageUrl
        $imgUrl = "$($uri.Scheme)://$($uri.Host)$imgUrl"
    }

    if (Download-RawUrl -Url $imgUrl -OutFile $OutFile) {
        $kb = [Math]::Round(((Get-Item $OutFile).Length / 1KB), 1)
        Write-Host "[OK] $(Split-Path $OutFile -Leaf) ($kb KB)" -ForegroundColor Green
        return $true
    }

    Write-Host "[ERR] Fallo al descargar imagen OG: $imgUrl" -ForegroundColor Red
    return $false
}

function Prompt-ManualImageUrl {
    param([string]$FileName, [string]$OutFile)
    while ($true) {
        Write-Host ""
        Write-Host "[MANUAL] Fallo la descarga automatica de: $FileName" -ForegroundColor Yellow
        $inputVal = Read-Host "Pega una URL directa de imagen, una pagina web o arrastra un archivo local (Enter para omitir)"
        if ([string]::IsNullOrWhiteSpace($inputVal)) {
            Write-Host "[SKIP] Omitido: $FileName" -ForegroundColor DarkGray
            return $false
        }
        $clean = $inputVal.Trim().Trim('"').Trim("'")

        if (Test-Path -LiteralPath $clean -PathType Leaf) {
            Copy-Item -LiteralPath $clean -Destination $OutFile -Force
            $kb = [Math]::Round(((Get-Item $OutFile).Length / 1KB), 1)
            Write-Host "[OK] Copiado desde archivo local: $FileName ($kb KB)" -ForegroundColor Green
            return $true
        }

        if ($clean -match '^https?://') {
            if (Download-RawUrl -Url $clean -OutFile $OutFile) {
                $kb = [Math]::Round(((Get-Item $OutFile).Length / 1KB), 1)
                Write-Host "[OK] Descarga manual directa: $FileName ($kb KB)" -ForegroundColor Green
                return $true
            }
            Write-Host "[INFO] No parecia imagen directa, buscando og:image en la pagina..." -ForegroundColor Cyan
            if (Download-OgImage -PageUrl $clean -OutFile $OutFile) {
                return $true
            }
        }
        Write-Host "[ERR] No se pudo obtener una imagen valida desde esa entrada. Intenta otra o presiona Enter para omitir." -ForegroundColor Red
    }
}

Write-Host "Descargando imagenes para Uma Musume Pretty Derby (Maurice)..." -ForegroundColor Cyan

$items = @(
    @{
        Name = "01-uma-musume-maurice-key-visual.jpg"
        Urls = @(
            "https://www.4gamer.net/games/414/G041434/20261231001/",
            "https://news.denfaminicogamer.jp/news/270101z"
        )
    },
    @{
        Name = "02-uma-musume-maurice-cm-grass-wonder.jpg"
        Urls = @(
            "https://news.denfaminicogamer.jp/news/270101z",
            "https://www.oricon.co.jp/news/2503538/full/"
        )
    },
    @{
        Name = "03-uma-musume-maurice-oricon.jpg"
        Urls = @(
            "https://www.oricon.co.jp/news/2503538/full/",
            "https://www.4gamer.net/games/414/G041434/20261231001/"
        )
    }
)

foreach ($item in $items) {
    $outPath = Join-Path $ImgDir $item.Name
    $ok = $false
    foreach ($u in $item.Urls) {
        if (Download-OgImage -PageUrl $u -OutFile $outPath) {
            $ok = $true
            break
        }
    }
    if (-not $ok) {
        [void](Prompt-ManualImageUrl -FileName $item.Name -OutFile $outPath)
    }
}

Write-Host "Proceso finalizado." -ForegroundColor Cyan
