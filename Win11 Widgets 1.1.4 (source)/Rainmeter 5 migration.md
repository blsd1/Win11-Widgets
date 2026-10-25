# Win11 Widgets 1.1.5: Rainmeter 5 migration

All widget variants now use Rainmeter 5 native syntax and measures. Install
Rainmeter 5.0 or later, then refresh all skins to load the changes. Save a layout
first if you want to preserve current positions before installing the package.

## API replacements

| Previous declaration or call | Rainmeter 5 implementation |
| --- | --- |
| `Measure=Plugin` and `Plugin=Win7AudioPlugin` | `Measure=Audio`, named `MeasureAudio` |
| `Plugin=PowerPlugin` | `Measure=Power` |
| `Plugin=RunCommand` / `Plugin=Plugin\RunCommand` | `Measure=RunCommand` |
| `Plugin=PerfMon` / `Plugin=UsageMonitor` | Native `PerfMon` / `UsageMonitor` measures |
| `Plugin=SysInfo` / `Plugin=WiFiStatus` | Native `SysInfo` / `WiFiStatus` measures |
| `Plugin=WebParser.dll` / `Plugin=InputText` | Native `WebParser` / `InputText` measures |
| Helper `!CommandMeasure ... Run` actions | `!RunCommand:Run` |
| LayoutSwitcher `SysInfoType=NUM_MONITORS` | Calc measure using `[$DisplayCount]` |
| Battery `IfEqual` / `IfBelow` actions | `IfCondition` / `IfTrueAction` |
| `%WINDIR%` in Volume | `[%WINDIR]` |
| Lua option/variable setter bangs | `SKIN:SetOption` / `SKIN:SetVariable` |
| Lua file access for helper files and layouts | Unicode-aware `ReadTextFile` / `WriteTextFile` |

The shared variables include sets `SyntaxVersion=2` for all 55 widget variants.
The remaining `measure:GetStringValue()` call is a supported measure-object method;
it is different from the deprecated global Lua `function GetStringValue()` callback.
No global callbacks, `PROPERTIES` tables, Image `Path` options or WebParser
`ForceReload` options were found in active source.

## Deliberately retained behavior

- Spotify's Windows media helper selects Spotify specifically. Replacing it with
  `NowPlaying` and `PlayerName=Windows` could select a different active media app.
- Weather uses native InputText with its existing location-confirmation flow.
  Changing it to TextEdit would require a separate input-flow and layout change.
- Current fonts, vector icon glyphs, weather images and graph geometry are retained.
- Invisible-update throttling is not applied to heartbeat-based helpers: slowing
  those updates could make a running helper think its widget was unloaded.
- Volume's native Mouse measure retains dragging and release outside the card.

## Verification and rollback

Run the offline native-engine check from this folder:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "Tests\Test-Rainmeter5.ps1"
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "@Resources\Scripts\Test-BackdropScaling.ps1"
```

The first check copies the suite and uses a separate Rainmeter settings file under
TEMP. It stubs external programs and web requests, loads every variant, checks
Unicode device/media fixtures and exercises the native RunCommand action. It does
not change your running Rainmeter settings. Its temporary logs remain available
at the path printed by the check. The second check verifies backdrop-size scaling.

After refreshing your actual desktop, check text alignment, mute/volume dragging
and feedback, weather location entry, Spotify controls, device batteries, and
layout switching on your monitors.

The working installation's pre-migration sources were saved in
`dist\Win11 Widgets 1.1.4 before Rainmeter 5 migration.zip`. To roll back, exit
Rainmeter, restore that archive into the Win11 Widgets folder, and restart Rainmeter.
That installation-specific backup is not included in this source-only export.

Build the new installer with `powershell.exe -NoProfile -ExecutionPolicy Bypass
-File .\Build-Package.ps1`. Build output and tests are excluded from the installer.

References: [Rainmeter 5 changes](https://www.rainmeter.net/changes-5.0/),
[Lua API](https://docs-v5.rainmeter.net/manual/lua-scripting/),
[Audio measure](https://docs-v5.rainmeter.net/manual/measures/audio/).
