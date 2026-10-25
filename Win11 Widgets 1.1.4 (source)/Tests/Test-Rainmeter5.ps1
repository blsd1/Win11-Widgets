param([string]$RainmeterExe = 'C:\Program Files\Rainmeter\Rainmeter.exe')
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$testRoot = Join-Path $env:TEMP ('Win11Widgets-Rainmeter5-' + [char]0x17E + '-' + [guid]::NewGuid().ToString('N'))
$skins = Join-Path $testRoot 'Skins'
$suite = Join-Path $skins 'Win11 Widgets'
[void][IO.Directory]::CreateDirectory($suite)
[void][IO.Directory]::CreateDirectory((Join-Path $testRoot 'Win11Widgets'))
$unicodeName = 'Test ' + [char]0x17E + [char]0xE9
$devices = "updated=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())`nfixture|mouse|$unicodeName|73|discharging`n"
[IO.File]::WriteAllText((Join-Path $testRoot 'Win11Widgets/devices.txt'), $devices, (New-Object Text.UTF8Encoding($false)))
$media = "updated=$([DateTimeOffset]::UtcNow.ToUnixTimeSeconds())`nstatus=playing`ntitle=$unicodeName`nartist=Test Artist`nposition=61`nduration=120`ncover=`n"
[IO.File]::WriteAllText((Join-Path $testRoot 'Win11Widgets/media.txt'), $media, (New-Object Text.UTF8Encoding($false)))
foreach ($item in Get-ChildItem -LiteralPath $root -Force | Where-Object { $_.Name -notin @('dist', 'Tests', 'win 11 source pack', '.git', '.codex', '.agents') }) {
    Copy-Item -LiteralPath $item.FullName -Destination $suite -Recurse
}
# Exercise the actual installed engine against disposable copies. Prevent external
# programs, network requests and device helpers from running in this offline check.
$script:stubbed = New-Object 'Collections.Generic.List[string]'
foreach ($file in Get-ChildItem -LiteralPath $suite -Recurse -Filter '*.ini') {
    $text = [IO.File]::ReadAllText($file.FullName)
    $text = [regex]::Replace($text, '(?ms)^\[([^\]\r\n]+)\]\r?\n(?:(?!^\[).)*', {
        param($match)
        $block = $match.Value
        if ($block -match '(?im)^Plugin=(?:Plugin\\)?(?:RunCommand|WebParser(?:\.dll)?)\s*$' -or
            $block -match '(?im)^Measure=(?:RunCommand|WebParser)\s*$') {
            $script:stubbed.Add($match.Groups[1].Value)
            $block = [regex]::Replace($block, '(?m)^Measure=.*$', 'Measure=String')
            $block = [regex]::Replace($block, '(?m)^Plugin=.*\r?\n', '')
        }
        $block
    })
    [IO.File]::WriteAllText($file.FullName, $text, (New-Object Text.UTF8Encoding($false)))
}
$stubNames = @($script:stubbed | Sort-Object -Unique) -join '|'
foreach ($file in Get-ChildItem -LiteralPath $suite -Recurse -File -Include '*.ini', '*.lua') {
    $text = [IO.File]::ReadAllText($file.FullName)
    $text = [regex]::Replace($text, '\[!(?:CommandMeasure\s+(?:' + $stubNames + ')\s+"?(?:Run|Kill|Close)"?|RunCommand:(?:Run|Kill|Close)\s+(?:' + $stubNames + '))\]', '')
    # Preserve BOM on Lua scripts so the engine uses Unicode mode.
    [IO.File]::WriteAllText($file.FullName, $text, (New-Object Text.UTF8Encoding($file.Extension -eq '.lua')))
}
$variants = @(Get-ChildItem -LiteralPath $suite -Recurse -Filter '*.ini' | Where-Object { $_.FullName -notlike (Join-Path $suite '@Resources\*') -and $_.Name -ne 'RMSKIN.ini' } | Sort-Object FullName)
$driverDir = Join-Path $skins 'MigrationTest'
[void][IO.Directory]::CreateDirectory($driverDir)
[IO.File]::WriteAllText((Join-Path $driverDir 'Assertions.lua'), @'
function Update()
    local config = SKIN:GetVariable('CURRENTCONFIG')
    local expected = 'Test ' .. string.char(197, 190, 195, 169)
    if config:match('\\Devices$') then
        assert(SKIN:GetMeter('DevName1'):GetOption('Text') == expected, 'Unicode device name was corrupted')
        assert(SKIN:GetMeter('DevPercent1'):GetOption('Text') == '73%', 'Device battery fixture was not parsed')
    elseif config:match('\\Spotify$') then
        assert(SKIN:GetMeasure('MeasureTrack'):GetStringValue() == expected, 'Unicode media title was corrupted')
        assert(SKIN:GetMeasure('MeasurePosition'):GetStringValue() == '1:01', 'Media timeline fixture was not parsed')
    elseif config:match('\\Volume$') then
        local sound = SKIN:GetVariable('VolumeFeedbackSound')
        assert(not sound:find('%%WINDIR%%') and not sound:find('[%%WINDIR]', 1, true), 'Environment variable is unresolved')
        assert(sound:match('Media\\Windows Background%.wav$'), 'Feedback sound path is invalid')
    elseif config:match('\\Performance %- Combo$') and SKIN:GetVariable('CURRENTFILE') == 'Combo-Wide.ini' then
        local value = SKIN:GetMeter('Value4')
        local width = SKIN:ParseFormula(value:GetOption('ClipStringW'))
        assert(width > 0, 'Network clipping width is invalid')
        assert(value:GetX() + width <= SKIN:GetMeter('Top5'):GetX(), 'Network text overlaps the GPU graph')
    end
    return 1
end
'@, (New-Object Text.UTF8Encoding($true)))
foreach ($variant in $variants) {
    [IO.File]::AppendAllText($variant.FullName, "`r`n[MigrationAssertions]`r`nMeasure=Script`r`nScriptFile=$driverDir\Assertions.lua`r`nUpdateDivider=-1`r`n")
}
[IO.File]::WriteAllText((Join-Path $testRoot 'result.txt'), '')
$commands = New-Object Text.StringBuilder
foreach ($variant in $variants) {
    $relative = $variant.DirectoryName.Substring($skins.Length + 1)
    [void]$commands.Append('[!ActivateConfig "' + $relative + '" "' + $variant.Name + '"][!Delay 180]')
}
[void]$commands.Append('[!CommandMeasure Driver "Finish()"]')
$driver = @"
[Rainmeter]
SyntaxVersion=2
Update=100
OnRefreshAction=[!RunCommand:Run NativeRun]$commands
[Variables]
NativeRunFinished=0
[NativeRun]
Measure=RunCommand
Program=[%WINDIR]\System32\cmd.exe
Parameter=/c echo native-command-ok
OutputType=ANSI
State=Hide
FinishAction=[!SetVariable NativeRunFinished 1]
UpdateDivider=-1
[Driver]
Measure=Script
ScriptFile=Driver.lua
UpdateDivider=-1
[Text]
Meter=String
Text=Migration verification
"@
[IO.File]::WriteAllText((Join-Path $driverDir 'Driver.ini'), $driver)
$lua = @'
function Finish()
    local ok, message = pcall(Check)
    if not ok then print(message) end
    SKIN:WriteTextFile(SKIN:GetVariable('SETTINGSPATH') .. 'result.txt', ok and 'completed' or 'failed', 'UTF-8')
    SKIN:Bang('!Quit')
end
function Check()
    assert(SKIN:GetVariable('NativeRunFinished') == '1', 'Native RunCommand bang did not finish')
    assert(SKIN:GetMeasure('NativeRun'):GetStringValue():find('native%-command%-ok'), 'Native RunCommand output missing')
end
'@
[IO.File]::WriteAllText((Join-Path $driverDir 'Driver.lua'), $lua, (New-Object Text.UTF8Encoding($true)))
$settings = "[Rainmeter]`r`nSkinPath=$skins\`r`nLogging=1`r`nDisableAutoUpdate=1`r`nTrayIcon=0`r`n[MigrationTest]`r`nActive=1`r`nWindowX=0`r`nWindowY=0`r`n"
$ini = Join-Path $testRoot 'Rainmeter.ini'
[IO.File]::WriteAllText($ini, $settings, [Text.Encoding]::Unicode)
$startInfo = New-Object Diagnostics.ProcessStartInfo
$startInfo.FileName = $RainmeterExe
$startInfo.Arguments = '"' + $ini + '"'
$startInfo.UseShellExecute = $false
$startInfo.WindowStyle = [Diagnostics.ProcessWindowStyle]::Hidden
$startInfo.EnvironmentVariables['TEMP'] = $testRoot
$startInfo.EnvironmentVariables['TMP'] = $testRoot
$process = [Diagnostics.Process]::Start($startInfo)
try {
    if (-not $process.WaitForExit(45000)) { throw 'Isolated Rainmeter verification timed out.' }
}
finally { if (-not $process.HasExited) { $process.Kill() } }
$log = [IO.File]::ReadAllText((Join-Path $testRoot 'Rainmeter.log'))
$errors = @($log -split '\r?\n' | Where-Object { $_ -match '^ERRO ' })
$loaded = @($log -split '\r?\n' | Where-Object { $_ -match 'Win11 Widgets\\.*: Refreshing skin' })
Write-Output "Verification files: $testRoot"
if ($errors.Count) { $errors | Write-Output; throw "$($errors.Count) Rainmeter errors." }
if ([IO.File]::ReadAllText((Join-Path $testRoot 'result.txt')).Trim() -ne 'completed') { throw 'Driver did not complete.' }
if ($loaded.Count -lt $variants.Count) { throw "Only $($loaded.Count) of $($variants.Count) widget variants loaded." }
Write-Output "PASS: $($variants.Count) widget variants loaded by Rainmeter with no errors (external programs and network requests stubbed)."
