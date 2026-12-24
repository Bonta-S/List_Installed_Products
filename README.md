# List_Installed_Products

A Windows PowerShell script that inventories every piece of software on a
machine — Store/UWP apps, traditional Win32 installations, inbox system apps,
and (optionally) portable executables — and exports the result to a single CSV.

## Why this exists

Most "get installed software" one-liners use
`Get-CimInstance Win32_Product`. That class is dangerous on production
machines: **querying it silently triggers a Windows Installer self-repair /
reconfigure of every MSI-installed application.** This script avoids
`Win32_Product` entirely and instead reads the registry uninstall keys and
AppX package data directly.

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+
- Windows (uses `Get-AppxPackage` and the registry)
- No admin rights required, though some locations may be skipped without them

## Usage

```powershell
# Standard run — writes InstalledAppsReport.csv to your desktop
.\List_installed_products.ps1

# Fast run — skip the slow heuristic .exe scan
.\List_installed_products.ps1 -SkipPortableScan

# Custom output location, open the report when done
.\List_installed_products.ps1 -OutputFile C:\Temp\inventory.csv -OpenCsv
```

### Parameters

| Parameter            | Description                                                                 |
|----------------------|-----------------------------------------------------------------------------|
| `-OutputFile`        | Full path of the output CSV. Defaults to the desktop.                       |
| `-SkipPortableScan`  | Skips the recursive `*.exe` scan of Program Files and `%LOCALAPPDATA%`. Recommended when you only need registered installations. |
| `-OpenCsv`           | Opens the finished report with the default CSV handler.                     |

## Output

A UTF-8 CSV with one row per discovered item:

| Column          | Contents                                        |
|-----------------|-------------------------------------------------|
| `Name`          | Application or executable name                  |
| `Version`       | Version string (empty for portable executables) |
| `Publisher`     | Publisher (empty for portable executables)      |
| `InstallLocation` | Install directory                             |
| `Type`          | One of: `UWP/Store`, `Win32`, `System/Inbox`, `Portable (heuristic)` |

Note that `UWP/Store` and `System/Inbox` intentionally overlap — an app can
appear in both sections. Filter on the `Type` column as needed.

## Caveats

- The **portable scan** lists every `.exe` found up to 4 directory levels deep;
  it is a discovery aid, not a list of true portable applications. Expect a
  few thousand rows.
- Windows Store app versions use a 4-part scheme (`1.2.3.0`) that differs
  from the vendor version strings in the registry.
- Per-user vs. per-machine installs: HKLM keys capture machine-wide installs,
  HKCU captures per-user installs for the *current* user only.

## License

MIT — see [LICENSE](LICENSE).
