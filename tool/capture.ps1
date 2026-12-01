param([string]$Device = '127.0.0.1:5555')

$ErrorActionPreference = 'Stop'
$adb = Get-Command adb -ErrorAction SilentlyContinue
$adbPath = if ($adb) { $adb.Source } else { Join-Path $env:LOCALAPPDATA 'Android/Sdk/platform-tools/adb.exe' }
if ((& $adbPath -s $Device get-state) -ne 'device') { throw "Android device $Device is unavailable." }
function Get-Override([string]$Property, [string]$Pattern) {
    $output = (& $adbPath -s $Device shell wm $Property) -join ' '
    return [regex]::Match($output, $Pattern).Groups[1].Value
}
$size = Get-Override 'size' 'Override size: (\d+x\d+)'
$density = Get-Override 'density' 'Override density: (\d+)'

Push-Location (Join-Path $PSScriptRoot '..')
try {
    & $adbPath -s $Device shell wm size 750x1624
    & $adbPath -s $Device shell wm density 320
    flutter drive -d $Device --debug --no-enable-impeller --driver=test_driver/boards.dart --target=integration_test/boards_test.dart
    if ($LASTEXITCODE -ne 0) { throw 'Android screen capture failed.' }
} finally {
    & $adbPath -s $Device shell wm size $(if ($size) { $size } else { 'reset' })
    & $adbPath -s $Device shell wm density $(if ($density) { $density } else { 'reset' })
    Pop-Location
}
