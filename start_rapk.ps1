param(
    [string]$NgrokPath = "ngrok",
    [string]$FlutterProjectPath = ".\\ProjetoRAPK-main",
    [string]$BridgePath = ".\\ProjetoRAPK-main\\file_bridge_service",
    [string]$FlutterDevice = "",
    [switch]$SkipFlutter,
    [switch]$LocalOnly
)

$ErrorActionPreference = "Stop"

function Write-Step {
    param([string]$Message)
    Write-Host "[RAPK] $Message" -ForegroundColor Cyan
}

function Test-CommandExists {
    param([string]$CommandName)

    try {
        Get-Command $CommandName -ErrorAction Stop | Out-Null
        return $true
    } catch {
        return $false
    }
}

function Get-BasePythonCommand {
    $candidates = @("py", "python", "python3")

    foreach ($candidate in $candidates) {
        if (Test-CommandExists $candidate) {
            return $candidate
        }
    }

    throw "Python nao encontrado no PATH. Instale Python 3 e tente novamente."
}

function Ensure-BridgePython {
    param(
        [string]$BridgePath,
        [string]$VenvPythonPath
    )

    if (Test-Path $VenvPythonPath) {
        return $VenvPythonPath
    }

    $basePython = Get-BasePythonCommand
    $requirementsPath = Join-Path $BridgePath "requirements.txt"

    Write-Step "Virtualenv nao encontrada. Criando ambiente em $BridgePath\\.venv ..."

    if ($basePython -eq "py") {
        & $basePython -3 -m venv (Join-Path $BridgePath ".venv") | Out-Null
    } else {
        & $basePython -m venv (Join-Path $BridgePath ".venv") | Out-Null
    }

    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $VenvPythonPath)) {
        throw "Falha ao criar a virtualenv em '$BridgePath\\.venv'."
    }

    Write-Step "Instalando dependencias do file bridge..."
    & $VenvPythonPath -m pip install -r $requirementsPath | Out-Null

    if ($LASTEXITCODE -ne 0) {
        throw "Falha ao instalar as dependencias de '$requirementsPath'."
    }

    return $VenvPythonPath
}

function Wait-ForHealth {
    param(
        [string]$Url,
        [int]$TimeoutSeconds = 20
    )

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        try {
            $response = Invoke-RestMethod -Uri $Url -Method Get -TimeoutSec 3
            if ($response.status -eq "ok") {
                return $true
            }
        } catch {
            Start-Sleep -Milliseconds 800
        }
    }

    return $false
}

function Get-NgrokPublicUrl {
    param([int]$TimeoutSeconds = 20)

    $deadline = (Get-Date).AddSeconds($TimeoutSeconds)
    while ((Get-Date) -lt $deadline) {
        try {
            $response = Invoke-RestMethod -Uri "http://127.0.0.1:4040/api/tunnels" -Method Get -TimeoutSec 3
            $httpsTunnel = $response.tunnels | Where-Object { $_.public_url -like "https://*" } | Select-Object -First 1
            if ($httpsTunnel) {
                # Print clearer tunnel details for user and logs
                $addr = ""
                if ($httpsTunnel.config -and $httpsTunnel.config.addr) { $addr = $httpsTunnel.config.addr }
                $proto = $httpsTunnel.proto
                $name = $httpsTunnel.name
                Write-Step ("Ngrok tunnel detected -> public_url={0} proto={1} name={2} local_addr={3}" -f $httpsTunnel.public_url, $proto, $name, $addr)
                return $httpsTunnel.public_url
            }
        } catch {
            Start-Sleep -Milliseconds 800
        }
    }

    throw "Nao foi possivel obter a URL publica do ngrok em http://127.0.0.1:4040."
}

function Get-PreferredLocalIpv4 {
    $candidates = Get-NetIPAddress -AddressFamily IPv4 -ErrorAction SilentlyContinue |
        Where-Object {
            $_.IPAddress -notlike "127.*" -and
            $_.IPAddress -notlike "169.254.*" -and
            $_.PrefixOrigin -ne "WellKnown"
        } |
        Sort-Object -Property SkipAsSource, InterfaceMetric

    $preferred = $candidates | Select-Object -First 1
    if (-not $preferred) {
        throw "Nao foi possivel detectar o IPv4 local do PC."
    }

    return $preferred.IPAddress
}

$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$bridgeFullPath = Resolve-Path (Join-Path $root $BridgePath)
$flutterFullPath = Resolve-Path (Join-Path $root $FlutterProjectPath)
$venvPython = Join-Path $bridgeFullPath ".venv\\Scripts\\python.exe"
$ngrokProcess = $null

$venvPython = Ensure-BridgePython -BridgePath $bridgeFullPath -VenvPythonPath $venvPython

if (-not $LocalOnly -and -not (Test-CommandExists $NgrokPath)) {
    throw "Ngrok nao encontrado. Informe o caminho em -NgrokPath ou adicione ao PATH."
}

Write-Step "Iniciando file bridge service..."
$bridgeProcess = Start-Process -FilePath $venvPython -ArgumentList "server.py" -WorkingDirectory $bridgeFullPath -PassThru

if (-not (Wait-ForHealth -Url "http://127.0.0.1:3000/health")) {
    throw "O file bridge nao respondeu em http://127.0.0.1:3000/health."
}

$serverUrl = "http://127.0.0.1:3000"

if (-not $LocalOnly) {
    Write-Step "Iniciando ngrok na porta 3000..."
    $ngrokProcess = Start-Process -FilePath $NgrokPath -ArgumentList "http", "3000" -PassThru
    $serverUrl = Get-NgrokPublicUrl
    Write-Step "URL publica detectada: $serverUrl"
} else {
    $localIp = Get-PreferredLocalIpv4
    $serverUrl = "http://${localIp}:3000"
    Write-Step "Modo local habilitado. URL local detectada: $serverUrl"
}

$flutterCmdParts = @("flutter", "run", "--dart-define=PDF_SERVER_URL=$serverUrl")
if ($FlutterDevice.Trim()) {
    $flutterCmdParts += @("-d", $FlutterDevice.Trim())
}

$flutterCommand = $flutterCmdParts -join " "

Write-Host ""
Write-Step "Processos em execução:"
Write-Host ("  Bridge PID : {0}" -f $($bridgeProcess.Id)) -ForegroundColor Green
if ($ngrokProcess) {
    Write-Host ("  Ngrok PID  : {0}" -f $($ngrokProcess.Id)) -ForegroundColor Green
}
Write-Host ("\n  Server URL : {0}\n" -f $serverUrl) -ForegroundColor Yellow


if ($SkipFlutter) {
    Write-Step "Execute este comando para abrir o app:"
    Write-Host $flutterCommand -ForegroundColor Yellow
    return
}

Write-Step "Iniciando app Flutter..."
Push-Location $flutterFullPath
try {
    Invoke-Expression $flutterCommand
} finally {
    Pop-Location
}
