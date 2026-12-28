$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ImgDir = Join-Path $ScriptDir "imagenes"
if (-not (Test-Path $ImgDir)) {
    New-Item -ItemType Directory -Path $ImgDir | Out-Null
}

$Headers = @{ "User-Agent" = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36" }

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
            $imgUrl = $m.Groups[1].Value -replace '&amp;', '&'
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

Write-Host "Descargando imagenes para Universos compartidos en el anime mecha..." -ForegroundColor Cyan

# Miniaturas oficiales de YouTube (16:9 limpias)
Download-ValidImage -Url "https://i.ytimg.com/vi/pD7eBqTy__E/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "01-gundam-hathaway-portada.jpg") | Out-Null
Download-ValidImage -Url "https://i.ytimg.com/vi/fGGTf044UPI/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "02-macross-frontier-lion.jpg") | Out-Null
Download-ValidImage -Url "https://i.ytimg.com/vi/URDuc5-ml_c/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "05-gunbuster-diebuster.jpg") | Out-Null
Download-ValidImage -Url "https://i.ytimg.com/vi/s6EgAeVGDKw/maxresdefault.jpg" -OutFile (Join-Path $ImgDir "09-super-robot-wars-30.jpg") | Out-Null

# Artes oficiales via og:image desde Anime News Network
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=94" -OutFile (Join-Path $ImgDir "03-votoms-die-graue-hexe.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=6704" -OutFile (Join-Path $ImgDir "04-code-geass-lelouch.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=1170" -OutFile (Join-Path $ImgDir "06-gaogaigar.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=1188" -OutFile (Join-Path $ImgDir "07-byston-well-dunbine.jpg") | Out-Null
Download-OgImage -PageUrl "https://www.animenewsnetwork.com/encyclopedia/anime.php?id=1100" -OutFile (Join-Path $ImgDir "08-mazinger-z.jpg") | Out-Null

Write-Host "Descarga finalizada." -ForegroundColor Cyan
