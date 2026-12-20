# Win11 Widgets changelog

## 1.1.6 - 2026-12-20

### Fixed

- **Weather:** the degree sign is back on the current temperature, Feels Like and
  the 5-day forecast. It was lost in the previous release and is now written as
  `[\xB0]`, so a file-encoding change can't remove it again.
- **Weather:** Feels Like shows the apparent temperature instead of repeating the
  actual temperature.
- **Weather:** temperatures just below zero show `0°` instead of `-0°`.
- **Weather:** added space between the large temperature and its unit.
- **Layout switcher:** fixed a misspelled `DynamicVariables` option on the layout
  number.
- **Default settings:** the previous release shipped with a preset weather location,
  the Blur background and Layout 1 selected. New installs now start with automatic
  location, the Normal background and automatic layout.

### Updating

- Requires Rainmeter 5.0 or later.
- Installing over an older version resets widget settings. Right-click Weather to set
  your location again, and any widget to choose its background style.

## 1.1.5 - 2026-10-25

### Added

- Rainmeter 5 migration guide with API replacements, compatibility notes and
  rollback instructions.
- Offline verification that loads every widget variant in a separate Rainmeter
  instance and checks Unicode device/media data and native helper commands.
- Pre-migration 1.1.4 source backup in `dist` and a rebuilt 1.1.5 `.rmskin` package.

### Changed

- Migrated all 55 widget variants to Rainmeter 5 `SyntaxVersion=2`, including its
  accurate text rendering and explicit `[%VariableName]` environment syntax.
- Replaced 70 legacy plugin declarations with native measures: Audio, Power,
  RunCommand, PerfMon, UsageMonitor, SysInfo, WiFiStatus, WebParser and InputText.
- Replaced the old Win7Audio measure name and updated all volume references.
- Adopted native `!RunCommand:Run` actions for helper launches and refresh commands.
- Switched LayoutSwitcher's monitor count to the native `[$DisplayCount]` variable.
- Replaced Battery's legacy IfEqual/IfBelow actions with IfCondition actions.
- Made the Windows accent-palette query use an explicit native RunCommand program
  path with Rainmeter 5 environment syntax.
- Updated Lua helpers to native `SKIN:SetOption`, `SKIN:SetVariable`,
  `SKIN:ReadTextFile` and `SKIN:WriteTextFile` APIs. Unicode Lua scripts and paths
  preserve accented device names, song titles and user folder names.
- Kept Spotify-specific player selection, existing settings, widget sizes and
  refresh intervals. Existing heartbeat-based helpers still need regular updates.
- Updated all widget metadata and the installer to 1.1.5; Rainmeter 5 is required.

### Fixed

- Fixed Combo Wide's network text clipping, which could reference an unresolved
  column-padding variable when the layout was loaded or resized for extra disks.

### Verification

- Loaded all 55 variants in an isolated Rainmeter 5.0.0.5293 instance with no
  warnings or errors. External programs and network requests were stubbed for this check.
- Checked Unicode device/media fixtures, media timing, volume environment-variable
  expansion and the native RunCommand bang with the installed Rainmeter engine.
- Passed all 15 backdrop-scaling checks and verified the installer footer and
  every packaged file against the final source files.
- Live weather, hardware-helper operation, audible feedback and visual alignment
  still require a desktop check.

### Updating

- Requires Rainmeter 5.0 or later. Refresh all skins after updating to apply the
  native measures and syntax changes.

## 1.1.4 - 2026-10-25

### Fixed

- Kept volume-slider drag capture when the pointer moves above or below the widget,
  so releasing the mouse still plays the volume feedback sound once.
- Corrected blur/acrylic background dimensions and rounded corners for Windows
  display scaling, including 125%, 150%, 200% and higher, with Rainmeter 5.
- Accounted for both display DPI and individual widget zoom when clipping backgrounds.
- Added automatic widget refresh when Windows display settings change, so background
  clipping is recalculated for the new scale.

### Added

- Volume-bar release feedback using the Windows `Windows Background.wav` sound.
  Applies to Large, Medium, Small and Tiny through their shared volume controls.
- Display-scaling setup instructions and checks for background-size conversions.

### Changed

- Updated the suite version and all widget metadata to 1.1.4.
- The installer package now requires Rainmeter 5.0 or later. Rainmeter 5 provides
  native DPI rendering, which keeps widget text, icons and borders sharp when
  Windows display scaling is increased.

### Notes

- Refresh a widget after changing its zoom or moving it to a monitor with a different DPI.
- Volume feedback requires the Windows sound file and an unmuted audio output.
- Sharp display rendering was confirmed by the user on Rainmeter 5. The final
  volume drag-capture change still needs a desktop playback check.
