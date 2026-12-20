# Win11 Widgets

Windows 11 style desktop widgets for **Rainmeter 5.0 or later**.

**Version:** 1.1.6  
**Author:** ketamine, based on Win10 Widgets by TJ Markham.

![Win11 Widgets preview](Windows-11-Widgets.jpg)

## Widgets

Date and time, weather, battery, wireless-device batteries, volume, Spotify,
WiFi, disk space, CPU, memory, disk activity, network activity, GPU usage,
combined performance monitors, layout switching and dragging controls.

## Requirements

- Windows 11 and 64-bit Rainmeter 5.0 or later.
- Windows PowerShell for the bundled helper launchers.
- Internet access for weather and automatic location lookup.
- Supported hardware for wireless-device battery readings.

## Install

Build the installer using the command below, then double-click the `.rmskin`
file in `dist` and follow Rainmeter's installer.

For manual installation, copy this repository's widget folders and `@Resources`
into `Documents\Rainmeter\Skins\Win11 Widgets`. In Rainmeter, choose Refresh all,
then load the widgets you want. The skin folder should be named `Win11 Widgets`.

## Build an installer

From the repository root, run:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Build-Package.ps1
```

Output: `dist\Win11 Widgets 1.1.6.rmskin`.

`RMSKIN.ini` supplies the package version, author and minimum Rainmeter version.
The build script includes the complete runtime assets and required RMSKIN footer.
It excludes tests, build output and repository metadata from the installer.

## Verify changes

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\Tests\Test-Rainmeter5.ps1
powershell.exe -NoProfile -ExecutionPolicy Bypass -File .\@Resources\Scripts\Test-BackdropScaling.ps1
```

The native-engine check creates a temporary copy and a separate Rainmeter settings
file. It loads all 55 variants and checks Unicode data, media timing, volume sound
paths and network text clipping. External programs and web requests are stubbed;
live weather, hardware, visual alignment and audible feedback need desktop checks.

## Source layout

| Path | Contents |
| --- | --- |
| `@Resources/` | Shared styles, variables, templates, backdrop helper and tools |
| Widget folders | Rainmeter INI variants and widget-specific Lua/C#/PowerShell |
| `Tests/` | Isolated Rainmeter 5 verification |
| `Build-Package.ps1` | Installer build script |
| `RMSKIN.ini` | Package metadata |
| `CHANGELOG.md` | Release history |
| `Rainmeter 5 migration.md` | Migration details and compatibility notes |
| `Display scaling.md` | DPI setup and troubleshooting |

## Publishing on GitHub

Use the contents of this folder as your repository root. The provided `.gitignore`
keeps generated installers out of source control. Publish built `.rmskin` files
as release assets when you are ready.

This folder is a local source snapshot; no GitHub repository has been created or
uploaded. Review your preferred widget settings before sharing the sources.

## License and credits

The widget metadata declares Creative Commons BY-NC-SA 4.0. See [LICENSE.md](LICENSE.md).
Third-party tools retain their own licenses and attribution files.
