param([string]$Run='probe',[string]$Mode='--headless',[int]$Frames=8)
$ErrorActionPreference='Stop'
$testRoot=$PSScriptRoot
$hostDir=Join-Path $testRoot 'Defilade'
$env:APPDATA="$testRoot\profile"
$env:LOCALAPPDATA="$testRoot\local"
$env:DV_REPORT="$testRoot\$Run.json"
$proc=Start-Process -WindowStyle Hidden -PassThru -WorkingDirectory $hostDir -FilePath "$hostDir\Defilade.exe" -ArgumentList ($Mode+' --audio-driver Dummy --render-thread safe --quit-after '+$Frames+' --log-file "'+$testRoot+'\'+$Run+'.log"') -RedirectStandardError "$testRoot\$Run.err" -RedirectStandardOutput "$testRoot\$Run.out"
$proc.Id
