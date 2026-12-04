# 바탕화면에 'Claude 계정 전환' 바로가기를 만든다 (더블클릭 = 다른 계정으로 토글)
$script = Join-Path $PSScriptRoot 'claude-account.ps1'
$lnk = Join-Path ([Environment]::GetFolderPath('Desktop')) 'Claude 계정 전환.lnk'
$ws = New-Object -ComObject WScript.Shell
$s = $ws.CreateShortcut($lnk)
$s.TargetPath = (Get-Command pwsh).Source
$s.Arguments = "-NoProfile -ExecutionPolicy Bypass -Command `"& '$script' use; Start-Sleep 3`""
$s.WorkingDirectory = $PSScriptRoot
$s.WindowStyle = 7   # 최소화
$s.Save()
Write-Host "바로가기 생성: $lnk"
