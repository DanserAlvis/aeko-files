$ErrorActionPreference = "Stop"
[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

$dir = Join-Path $PSScriptRoot "imagenes"
if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir | Out-Null
}

$ua = "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36"

$direct = @(
    @{ file = "01-horizon-trailer-oficial.jpg"; url = "https://i.ytimg.com/vi/BaJQm9TLh4I/maxresdefault.jpg" },
    @{ file = "03-horizon-op-terminated.jpg";   url = "https://i.ytimg.com/vi/UwlDhO2vdec/maxresdefault.jpg" }
)

foreach ($item in $direct) {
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

$annFile = Join-Path $dir "02-horizon-ann-bonus-2018.jpg"
$annPage = "https://www.animenewsnetwork.com/news/2018-09-12/horizon-in-the-middle-of-nowhere-bonus-anime-previewed-in-2-new-videos/.136700"
if ((Test-Path $annFile) -and ((Get-Item $annFile).Length -ge 15000)) {
    Write-Host "[OK] Ya existe: 02-horizon-ann-bonus-2018.jpg ($([int]((Get-Item $annFile).Length / 1KB)) KB)"
} else {
    try {
        Write-Host "Descargando 02-horizon-ann-bonus-2018.jpg desde og:image..."
        $lines = curl.exe -sL --max-time 25 -A $ua $annPage
        $html = ($lines -join "`n")
        $m = [regex]::Match($html, '<meta[^>]+property=["'']og:image["''][^>]+content=["'']([^"'']+)["'']', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        if (-not $m.Success) {
            $m = [regex]::Match($html, '<meta[^>]+content=["'']([^"'']+)["''][^>]+property=["'']og:image["'']', [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
        }
        if ($m.Success) {
            $imgUrl = $m.Groups[1].Value -replace "&amp;", "&"
            curl.exe -sL --max-time 30 -A $ua -o $annFile $imgUrl | Out-Null
            if ((Test-Path $annFile) -and ((Get-Item $annFile).Length -ge 15000)) {
                Write-Host "[OK] 02-horizon-ann-bonus-2018.jpg ($([int]((Get-Item $annFile).Length / 1KB)) KB)"
            } else {
                if (Test-Path $annFile) { Remove-Item $annFile -Force }
                Write-Host "[AVISO] Archivo invalido (<15 KB) eliminado: 02-horizon-ann-bonus-2018.jpg"
            }
        } else {
            Write-Host "[ERROR] No se encontro og:image en $annPage"
        }
    } catch {
        if (Test-Path $annFile) { Remove-Item $annFile -Force }
        Write-Host "[ERROR] Fallo la descarga de 02-horizon-ann-bonus-2018.jpg: $($_.Exception.Message)"
    }
}
