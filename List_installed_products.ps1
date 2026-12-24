# Define Desktop path
$Desktop = [Environment]::GetFolderPath("Desktop")
$OutputFile = Join-Path $Desktop "InstalledAppsReport.csv"

# ---------------------------
# 1. Microsoft Store / UWP Apps (includes inbox apps)
# ---------------------------
$UWPApps = Get-AppxPackage | ForEach-Object {
    [PSCustomObject]@{
        Name            = $_.Name
        Version         = $_.Version.ToString()
        Publisher       = $_.Publisher
        InstallLocation = $_.InstallLocation
        Type            = "UWP/Store"
    }
}

# ---------------------------
# 2. Traditional Win32 Programs (from registry uninstall keys)
# ---------------------------
$RegPaths = @(
  "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*",
  "HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*",
  "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*"
)

$Win32Apps = foreach ($path in $RegPaths) {
    Get-ItemProperty $path -ErrorAction SilentlyContinue |
    Where-Object { $_.DisplayName } |
    ForEach-Object {
        [PSCustomObject]@{
            Name            = $_.DisplayName
            Version         = $_.DisplayVersion
            Publisher       = $_.Publisher
            InstallLocation = $_.InstallLocation
            Type            = "Win32"
        }
    }
}

# ---------------------------
# 3. System / Inbox Apps
# ---------------------------
$SystemApps = Get-AppxPackage |
    Where-Object { $_.IsFramework -or $_.Publisher -like "*Microsoft*" } |
    ForEach-Object {
        [PSCustomObject]@{
            Name            = $_.Name
            Version         = $_.Version.ToString()
            Publisher       = $_.Publisher
            InstallLocation = $_.InstallLocation
            Type            = "System/Inbox"
        }
    }

# ---------------------------
# 4. Portable Apps (heuristic scan)
# ---------------------------
$CommonDirs = @("C:\Program Files", "C:\Program Files (x86)", "$env:LOCALAPPDATA")
$PortableApps = foreach ($dir in $CommonDirs) {
    if (Test-Path $dir) {
        Get-ChildItem -Path $dir -Recurse -Include *.exe -ErrorAction SilentlyContinue |
        ForEach-Object {
            [PSCustomObject]@{
                Name            = $_.Name
                Version         = $null
                Publisher       = $null
                InstallLocation = $_.DirectoryName
                Type            = "Portable (heuristic)"
            }
        }
    }
}

# ---------------------------
# Combine all results
# ---------------------------
$AllApps = $UWPApps + $Win32Apps + $SystemApps + $PortableApps

# Export to CSV
$AllApps | Export-Csv -Path $OutputFile -NoTypeInformation -Encoding UTF8

Write-Host "App inventory exported to: $OutputFile"