# Build the Rainmeter installer archive, including the required 16-byte RMSKIN footer.
# Format: https://github.com/rainmeter/rainmeter/blob/master/Library/DialogInstall.h
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$root = $PSScriptRoot
$outputDir = Join-Path $root 'dist'
[void][IO.Directory]::CreateDirectory($outputDir)
$version = ([IO.File]::ReadAllLines((Join-Path $root 'RMSKIN.ini')) | Where-Object { $_ -match '^Version=' }) -replace '^Version=', ''
if ($version -notmatch '^\d+\.\d+\.\d+$') { throw 'Invalid release version.' }
$output = Join-Path $outputDir "Win11 Widgets $version.rmskin"
$files = @(Get-ChildItem -LiteralPath $root -Recurse -File | Where-Object {
    $relative = $_.FullName.Substring($root.Length + 1)
    $relative -notmatch '^(dist|Tests|win 11 source pack|\.git|\.codex|\.agents)(\\|$)' -and
    $relative -notin @('Build-Package.ps1', 'RMSKIN.ini', '.gitignore', '.gitattributes') -and
    $_.Extension -notin @('.rmskin', '.tmp', '.log')
})
$outputStream = [IO.File]::Open($output, [IO.FileMode]::Create, [IO.FileAccess]::ReadWrite)
$archive = New-Object IO.Compression.ZipArchive($outputStream, [IO.Compression.ZipArchiveMode]::Create)
try {
    [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, (Join-Path $root 'RMSKIN.ini'), 'RMSKIN.ini')
    foreach ($file in $files) {
        $relative = $file.FullName.Substring($root.Length + 1).Replace('\', '/')
        [void][IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $file.FullName, "Skins/Win11 Widgets/$relative", [IO.Compression.CompressionLevel]::Optimal)
    }
}
finally { $archive.Dispose() }
$stream = [IO.File]::Open($output, [IO.FileMode]::Open, [IO.FileAccess]::ReadWrite)
try {
    $zipLength = $stream.Length
    [void]$stream.Seek(0, [IO.SeekOrigin]::End)
    $writer = New-Object IO.BinaryWriter($stream)
    $writer.Write([long]$zipLength)
    $writer.Write([byte]0)
    $writer.Write([Text.Encoding]::ASCII.GetBytes("RMSKIN`0"))
    $writer.Flush()
}
finally { $stream.Dispose() }
Write-Output "Created $output ($($files.Count) skin files)."
