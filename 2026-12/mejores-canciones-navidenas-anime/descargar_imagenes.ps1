$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$dir = Join-Path $PSScriptRoot "imagenes"
if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir | Out-Null
}

$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"

$items = @(
    @{ file = "01-snow-halation-love-live.jpg";      url = "https://i.ytimg.com/vi/vJ3jNTH2QL0/maxresdefault.jpg" },
    @{ file = "02-holy-night-toradora.jpg";          url = "https://i.ytimg.com/vi/x3quxfLC-8k/maxresdefault.jpg" },
    @{ file = "03-winter-bells-detective-conan.jpg"; url = "https://i.ytimg.com/vi/WqPi7g_TKfA/maxresdefault.jpg" },
    @{ file = "04-jingle-bells-aqours.jpg";          url = "https://i.ytimg.com/vi/yJnSkoK0mzk/maxresdefault.jpg" },
    @{ file = "05-christmas-no-uta-poppin-party.jpg";url = "https://i.ytimg.com/vi/ssAEO_XmaSg/maxresdefault.jpg" }
)

foreach ($item in $items) {
    $out = Join-Path $dir $item.file
    if ((Test-Path $out) -and ((Get-Item $out).Length -ge 15000)) {
        Write-Host "[OK] Ya existe: $($item.file) ($([int]((Get-Item $out).Length / 1KB)) KB)"
        continue
    }
    try {
        Write-Host "Descargando $($item.file)..."
        Invoke-WebRequest -Uri $item.url -OutFile $out -UserAgent $ua -TimeoutSec 30
        $len = (Get-Item $out).Length
        if ($len -lt 15000) {
            Remove-Item $out -Force
            Write-Host "[AVISO] Archivo invalido (<15 KB) eliminado: $($item.file)"
        } else {
            Write-Host "[OK] $($item.file) ($([int]($len / 1KB)) KB)"
        }
    } catch {
        Write-Host "[ERROR] No se pudo descargar $($item.file): $($_.Exception.Message)"
        if (Test-Path $out) { Remove-Item $out -Force }
    }
}
