$ErrorActionPreference = "Stop"
$dir = Join-Path $PSScriptRoot "imagenes"
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir -Force | Out-Null }

$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/130.0.0.0 Safari/537.36"

$items = @(
    @{ file = "01-secret-saint-crunchyroll.jpg"; page = "https://www.crunchyroll.com/news/latest/2026/12/26/a-tale-of-the-secret-saint-season-2-anime-announced" },
    @{ file = "02-secret-saint-animecorner.jpg"; page = "https://animecorner.me/a-tale-of-the-secret-saint-season-2-announced/" },
    @{ file = "03-secret-saint-ann.jpg";         page = "https://www.animenewsnetwork.com/news/2026-12-26/a-tale-of-the-secret-saint-anime-gets-2nd-season/.245238" }
)

foreach ($it in $items) {
    $out = Join-Path $dir $it.file
    if ((Test-Path $out) -and ((Get-Item $out).Length -ge 15000)) {
        Write-Host "  [OK] Ya existe ($((Get-Item $out).Length) bytes): $($it.file)"
        continue
    }
    if (Test-Path $out) { Remove-Item $out -Force }

    Write-Host "  Descargando $($it.file)..."
    try {
        $html = (Invoke-WebRequest -Uri $it.page -UseBasicParsing -Headers @{ "User-Agent" = $ua }).Content
        if ($html -match '<meta[^>]+property="og:image"[^>]+content="([^"]+)"' -or $html -match '<meta[^>]+content="([^"]+)"[^>]+property="og:image"') {
            $imgUrl = $matches[1] -replace '&amp;', '&'
            curl.exe -L -f -sS -A $ua -H "Accept: image/avif,image/webp,image/apng,image/*,*/*;q=0.8" -w "  HTTP: %{http_code}`n" -o $out $imgUrl
            if ((Test-Path $out) -and ((Get-Item $out).Length -ge 15000)) {
                Write-Host "  [OK] $($it.file) ($((Get-Item $out).Length) bytes)"
            } else {
                Write-Host "  [ERROR] Archivo invalido o muy pequeno: $($it.file)"
                if (Test-Path $out) { Remove-Item $out -Force }
            }
        } else {
            Write-Host "  [ERROR] No se encontro og:image en $($it.page)"
        }
    } catch {
        Write-Host "  [ERROR] $($it.file): $($_.Exception.Message)"
        if (Test-Path $out) { Remove-Item $out -Force }
    }
}
