param([string]$GodotPath = 'C:\Users\User\Downloads\Godot_v4.7.2-stable_win64.exe\Godot_v4.7.2-stable_win64.exe')
$ErrorActionPreference='Stop'
if (-not (Test-Path -LiteralPath $GodotPath)) { throw 'Pass -GodotPath with the path to your Godot 4 executable.' }
& $GodotPath --path $PSScriptRoot
