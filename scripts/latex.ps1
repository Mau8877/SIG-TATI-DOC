# Tareas del proyecto. Se invoca con .\dev [accion] [titulo]
# Mantener este archivo en ASCII: Windows PowerShell 5.1 lee mal UTF-8 sin BOM.
param(
    [ValidateSet('ver', 'build', 'clean', 'nuevo')]
    [string]$Accion = 'ver',
    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$Titulo
)

$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
Set-Location $raiz

# MiKTeX falla si el PATH contiene un ejecutable en vez de una carpeta.
# Se limpia solo para este proceso.
$env:Path = ($env:Path -split ';' | Where-Object { $_ -and $_ -notmatch '\.exe\\?$' }) -join ';'

function Test-Herramientas {
    $faltan = 'latexmk', 'lualatex', 'biber', 'perl' |
        Where-Object { -not (Get-Command $_ -ErrorAction SilentlyContinue) }
    if ($faltan) {
        Write-Host "Faltan herramientas: $($faltan -join ', '). Revisa 'Requisitos' en el README." -ForegroundColor Red
        exit 1
    }
}

function Invoke-Compilacion {
    latexmk
    if ($LASTEXITCODE -ne 0) {
        Write-Host "La compilacion fallo. Detalle en build\main.log" -ForegroundColor Red
        return $false
    }
    Write-Host "PDF generado: build\main.pdf" -ForegroundColor Green
    return $true
}

function Open-Pdf {
    $pdf = Join-Path $raiz 'build\main.pdf'
    if (-not (Test-Path $pdf)) { return }

    $sumatra = @(
        "$env:LOCALAPPDATA\SumatraPDF\SumatraPDF.exe",
        "$env:ProgramFiles\SumatraPDF\SumatraPDF.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1

    if ($sumatra) {
        Start-Process $sumatra -ArgumentList '-reuse-instance', "`"$pdf`""
    }
    elseif (Get-Command code -ErrorAction SilentlyContinue) {
        code --reuse-window $pdf
    }
    else {
        Write-Host "Abre manualmente: $pdf" -ForegroundColor Yellow
    }
}

function New-Capitulo([string]$nombre) {
    if ([string]::IsNullOrWhiteSpace($nombre)) {
        Write-Host 'Uso: .\dev nuevo "Titulo del capitulo"' -ForegroundColor Yellow
        exit 1
    }

    # slug sin acentos ni simbolos
    $sinAcentos = $nombre.Normalize([Text.NormalizationForm]::FormD) -replace '\p{Mn}', ''
    $slug = ($sinAcentos.ToLowerInvariant() -replace '[^a-z0-9]+', '-').Trim('-')
    if (-not $slug) { Write-Host 'El titulo no es valido.' -ForegroundColor Red; exit 1 }

    $ultimo = Get-ChildItem capitulos -Directory |
        ForEach-Object { if ($_.Name -match '^(\d+)-') { [int]$Matches[1] } } |
        Measure-Object -Maximum
    $carpeta = '{0:D2}-{1}' -f ([int]$ultimo.Maximum + 1), $slug
    $destino = Join-Path $raiz "capitulos\$carpeta"

    foreach ($sub in 'secciones', 'imagenes', 'tablas') {
        New-Item -ItemType Directory -Force (Join-Path $destino $sub) | Out-Null
        New-Item -ItemType File (Join-Path $destino "$sub\.gitkeep") | Out-Null
    }

    $utf8 = New-Object System.Text.UTF8Encoding($false)
    $tituloTex = $nombre -replace '([&%#_$])', '\$1'
    $contenido = "\chapter{$tituloTex}`n\label{cap:$slug}`n`n\pendiente{redactar este cap\'itulo.}`n"
    [IO.File]::WriteAllText((Join-Path $destino 'capitulo.tex'), $contenido, $utf8)

    $indice = Join-Path $raiz 'capitulos\indice.tex'
    $texto = [IO.File]::ReadAllText($indice, $utf8).TrimEnd()
    [IO.File]::WriteAllText($indice, "$texto`n\capitulo{$carpeta}`n", $utf8)

    Write-Host "Capitulo creado en capitulos\$carpeta" -ForegroundColor Green
}

switch ($Accion) {
    'nuevo' { New-Capitulo ($Titulo -join ' ') }
    'clean' {
        if (Test-Path build) { Remove-Item build -Recurse -Force }
        Write-Host 'Carpeta build eliminada.' -ForegroundColor Green
    }
    'build' {
        Test-Herramientas
        if (-not (Invoke-Compilacion)) { exit 1 }
    }
    'ver' {
        Test-Herramientas
        if (Invoke-Compilacion) { Open-Pdf }
        Write-Host "`nVigilando cambios. Guarda un archivo y el PDF se actualiza. Ctrl+C para salir.`n" -ForegroundColor Cyan
        # -view=none: el visor ya esta abierto y se recarga solo
        latexmk -pvc -view=none
    }
}
