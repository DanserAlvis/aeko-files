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

function Download-ValidImage {
    param(
        [string]$Url,
        [string]$OutFile
    )
    try {
        $reqHeaders = @{}
        foreach ($k in $Headers.Keys) { $reqHeaders[$k] = $Headers[$k] }
        $reqHeaders["Accept"] = "image/avif,image/webp,image/apng,image/*,*/*;q=0.8"
        Invoke-WebRequest -Uri $Url -OutFile $OutFile -Headers $reqHeaders -TimeoutSec 30 -UseBasicParsing
        if (Test-Path $OutFile) {
            $len = (Get-Item $OutFile).Length
            if ($len -ge 15000) {
                Write-Host ("[OK] " + (Split-Path -Leaf $OutFile) + " (" + [math]::Round($len/1KB,1) + " KB)") -ForegroundColor Green
                return $true
            } else {
                Remove-Item $OutFile -Force
                Write-Host ("[SKIP <15KB] " + (Split-Path -Leaf $OutFile) + " (" + $len + " bytes)") -ForegroundColor Yellow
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
        $m = [regex]::Match($html, '<meta[^>]+property=["'']og:image["''][^>]+content=["'']([^"'']+)["'']', 'IgnoreCase')
        if (-not $m.Success) {
            $m = [regex]::Match($html, '<meta[^>]+content=["'']([^"'']+)["''][^>]+property=["'']og:image["'']', 'IgnoreCase')
        }
        if ($m.Success) {
            $imgUrl = ($m.Groups[1].Value -replace '&amp;', '&').Trim()
            if ($imgUrl.StartsWith("//")) { $imgUrl = "https:" + $imgUrl }
            return Download-ValidImage -Url $imgUrl -OutFile $OutFile
        } else {
            Write-Host ("[NO OG] " + $PageUrl) -ForegroundColor Yellow
            return $false
        }
    } catch {
        Write-Host ("[ERR PAGE] " + $PageUrl + ": " + $_.Exception.Message) -ForegroundColor Red
        return $false
    }
}

Write-Host "Descargando imagenes para Recomendacion Mobile Suit Gundam SEED..." -ForegroundColor Cyan

# Miniaturas oficiales 16:9 via og:image desde canales oficiales de Gundam en YouTube
Download-OgImage -PageUrl "https://www.youtube.com/watch?v=nhmAwClN1ak" -OutFile (Join-Path $ImgDir "01-gundam-seed-freedom-zero-portada.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.youtube.com/watch?v=Gsj6ToFTGgc" -OutFile (Join-Path $ImgDir "02-gundam-seed-freedom-trailer.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.youtube.com/watch?v=1pn440CcaFs" -OutFile (Join-Path $ImgDir "03-gundam-seed-after-phase.jpg") | Out-Null

Write-Host "Descarga finalizada." -ForegroundColor Cyan
