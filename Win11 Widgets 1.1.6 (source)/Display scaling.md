# Sharp widgets with Windows display scaling

Win11 Widgets 1.1.6 requires Rainmeter 5.0 or later and uses SyntaxVersion 2.

Rainmeter 4.5 renders these widgets before Windows enlarges them. That enlargement
can blur text, icons and borders at 125%, 150% and higher display scales.
Changing font antialiasing or enlarging the skin's bitmap does not fix this.

Rainmeter 5 renders skins at the monitor's actual DPI and redraws them when the
display scale changes. As of October 25, 2026, version 5 is a release candidate.

1. Save a Rainmeter layout using Manage > Layouts before upgrading.
2. Download Rainmeter 5 from https://www.rainmeter.net/changes-5.0/ and run its
   installer to update your existing installation.
3. Restart Rainmeter and refresh the widgets. Leave Windows display scaling at
   your preferred percentage.
4. Check text, icons, rounded borders and mouse controls at 125%, 150%, 200% and
   your display's highest available scale. Also check moving between monitors.

The backdrop helper now converts card dimensions and corner radius to physical
pixels using Rainmeter 5's DPI and zoom factors.
Windows display setting changes refresh the widgets automatically.
After changing a skin's zoom or moving it between monitors, refresh that skin to
reapply its blur/acrylic clipping region.

The helper's dimension conversions can be checked with:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "@Resources\Scripts\Test-BackdropScaling.ps1"
```

Reference: https://docs-v5.rainmeter.net/manual/scale-and-zoom/
