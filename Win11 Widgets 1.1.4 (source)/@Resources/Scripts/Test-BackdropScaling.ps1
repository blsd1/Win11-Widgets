$ErrorActionPreference = 'Stop'
Add-Type -Path (Join-Path $PSScriptRoot 'Backdrop.cs') -WarningAction SilentlyContinue
$type = [AppDomain]::CurrentDomain.GetAssemblies() | ForEach-Object { $_.GetType('Backdrop') } | Where-Object { $_ } | Select-Object -First 1
$flags = [Reflection.BindingFlags]'NonPublic,Static'
$parse = $type.GetMethod('ParseSize', $flags)
if ($parse.GetParameters().Count -ne 2) {
    throw 'Backdrop dimensions cannot account for display scaling.'
}
# Real card dimensions at fractional and large display scales, including zoom.
$cases = @(
    @('361', 1.0, 361), @('361', 1.25, 451),
    @('122', 1.25, 153), @('8', 1.25, 10),
    @('361', 1.5, 542), @('361', 2.0, 722),
    @('361', 5.0, 1805), @('361', 1.875, 677),
    @('361.4', 1.5, 542), @('0', 2.0, 0)
)
foreach ($case in $cases) {
    $actual = $parse.Invoke($null, @([string]$case[0], [double]$case[1]))
    if ($actual -ne $case[2]) { throw "Size $($case[0]) at $($case[1]): expected $($case[2]), got $actual" }
}
$factor = $type.GetMethod('ParseScale', $flags)
foreach ($case in @(@('1.25', 1.25), @('2', 2.0), @('[$SkinDpiFactor]', 1.0), @('0', 1.0), @('NaN', 1.0))) {
    $actual = $factor.Invoke($null, @([string]$case[0]))
    if ($actual -ne $case[1]) { throw "Invalid scale conversion: $($case[0]) -> $actual" }
}
'PASS: 10 dimension cases and 5 scale compatibility cases.'
