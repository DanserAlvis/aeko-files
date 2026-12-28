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
    "Accept" = "image/avif,image/webp,image/apng,image/*,*/*;q=0.8"
}

function Download-ValidImage {
    param(
        [string]$Url,
        [string]$OutFile
    )
    try {
        Invoke-WebRequest -Uri $Url -OutFile $OutFile -Headers $Headers -TimeoutSec 30 -UseBasicParsing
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

Write-Host "Descargando imagenes para Recomendacion Mobile Suit Gundam Unicorn..." -ForegroundColor Cyan

# Miniaturas oficiales 16:9 limpias (Crunchyroll en YouTube)
Download-ValidImage -Url "https://i.ytimg.com/vi/nBfF7n2Flx4/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "01-gundam-unicorn-portada.jpg") | Out-Null
Download-ValidImage -Url "https://i.ytimg.com/vi/VLDZO-dN_ls/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "02-gundam-unicorn-re-i-am.jpg") | Out-Null
Download-ValidImage -Url "https://i.ytimg.com/vi/47YjiULRzu8/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "03-gundam-unicorn-bloody-f8.jpg") | Out-Null

Write-Host "Descarga finalizada." -ForegroundColor Cyan
