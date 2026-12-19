#Requires -RunAsAdministrator

# -- byad12.pages.dev/win-setup.ps1

# -- Ejecución: powershell -ExecutionPolicy Bypass -File .\win-setup.ps1

##############################################################
# ELIMINAR PROGRAMAS PREINSTALADOS
##############################################################
Write-Host "Eliminando OneDrive..."
taskkill /f /im OneDrive.exe
OneDriveSetup.exe /uninstall /allusers

$ProgramasEliminar = @(
    "Microsoft.BingNews"
    "Microsoft.BingWeather"
    "Microsoft.GetHelp"
    "Microsoft.Getstarted"
    "Microsoft.MicrosoftSolitaireCollection"
    "Microsoft.WindowsFeedbackHub"
    "Microsoft.ZuneVideo"
    "Clipchamp.Clipchamp"
    "MicrosoftTeams"
)

foreach ($Programa in $ProgramasEliminar) {
    Write-Host "Quitando $Programa..." -ForegroundColor Yellow
    Get-AppxPackage -Name $Programa -AllUsers | Remove-AppxPackage -AllUsers -ErrorAction SilentlyContinue
    Get-AppxProvisionedPackage -Online | Where-Object { $_.DisplayName -like "*$Programa*" } | ForEach-Object { Remove-AppxProvisionedPackage -Online -PackageName $_.PackageName -ErrorAction SilentlyContinue }
}

##############################################################
# INSTALAR INSTALADORES DESDE GITHUB
##############################################################
$carpetaDescargas = Join-Path ([Environment]::GetFolderPath("UserProfile")) "Downloads"

$ProgramasURLs = @(
    @{ Nombre = "rustyfiles"; Uri = "https://github.com/gelenmedya/rustyfiles/releases/latest/download/rustyfiles-win-Setup.exe"; Archivo = "rustyfiles-win-Setup.exe" }
    @{ Nombre = "spotifast";  Uri = "https://github.com/crmne/spotifast/releases/download/v0.18.0/spotifast-v0.18.0-x86_64-pc-windows-msvc.msi"; Archivo = "spotifast-v0.18.0-x86_64-pc-windows-msvc.msi" }
    @{ Nombre = "caido";      Uri = "https://caido.download/releases/v0.60.1/caido-desktop-v0.60.1-win-x86_64.exe"; Archivo = "caido-desktop-v0.60.1-win-x86_64.exe" }
)

foreach ($Programa in $ProgramasURLs) {
    $destino = Join-Path $carpetaDescargas $Programa.Archivo
    Write-Host "Descargando $($Programa.Nombre)..."
    Invoke-WebRequest -Uri $Programa.Uri -OutFile $destino
}

##############################################################
# INSTALAR PROGRAMAS DESDE WINGET
##############################################################
$ProgramasWinget = @(
    "7zip.7zip"
    "Klocman.BulkCrapUninstaller"
    "Cloudflare.Warp"
    "NetBird.NetBird"
    "Valve.Steam"
    "voidtools.Everything"
    "EpicGames.EpicGamesLauncher"
    "Git.Git"
    "HeidiSQL.HeidiSQL"
    "Microsoft.VisualStudioCode"
    "Insecure.Nmap"
    "OBSProject.OBSStudio"
    "Oracle.VirtualBox"
    "SublimeHQ.SublimeText.4"
    "desowin.USBPcap"
    "WinSCP.WinSCP"
    "WiresharkFoundation.Wireshark"
    "AntibodySoftware.WizTree"
    "Brave.Brave"
    "TheDocumentFoundation.LibreOffice"
    "Python.Python.3.14"
    "qBittorrent.qBittorrent"
    "ApacheFriends.Xampp"
    "Discord.Discord"
    "AILI-SS-Team.AILI-SS"
)

foreach ($Programa in $ProgramasWinget) {
    Write-Host "Instalando $Programa..."
    winget install -e --id $Programa --accept-source-agreements --accept-package-agreements
}

##############################################################
# INSTALAR CARACTERÍSTICAS NECESARIAS
##############################################################
Write-Host "Instalando wingetcreate..."
winget install wingetcreate # Para crear el manifiesto de AILI-SS en winget
