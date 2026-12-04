<#
  Claude 데스크톱 앱 계정 전환기
  사용법:
    claude-account.ps1 list              저장된 계정과 현재 계정 보기
    claude-account.ps1 save <이름>       지금 로그인된 계정을 <이름>으로 저장 (처음 한 번)
    claude-account.ps1 use  <이름>       앱을 닫고 <이름> 계정으로 바꿔서 다시 실행
                                         (<이름>이 처음이면 로그인 화면이 뜸 → 한 번 로그인하면 끝)
    claude-account.ps1 use               계정이 둘이면 다른 쪽으로 토글 (바탕화면 바로가기가 이것)
  원리: 앱을 닫은 뒤 로그인 정보(쿠키·웹 저장소·config.json 의 토큰 키)만 계정별 슬롯과 바꿔 끼운다.
        대화·세션·설정은 두 계정이 함께 쓴다.
  주의: 앱의 '로그아웃' 버튼을 누르면 그 계정 저장본도 무효가 된다 → 전환은 이 스크립트로만.
#>
param(
  [Parameter(Position = 0)][ValidateSet('list', 'save', 'use')][string]$Cmd = 'list',
  [Parameter(Position = 1)][string]$Name,
  [string]$DataDir = "$env:LOCALAPPDATA\Claude-Data\claude_pzs8sxrjxfjjc",
  [string]$Store = "$env:LOCALAPPDATA\Claude-Data-Accounts",
  [string]$AppId = 'Claude_pzs8sxrjxfjjc!Claude',
  [switch]$NoAppControl   # 시험용: 앱 종료·실행을 건너뜀
)
$ErrorActionPreference = 'Stop'

# 계정별로 바꿔 끼우는 항목 (DataDir 기준 상대경로)
$Items = @('Network', 'Local Storage', 'Session Storage',
           'IndexedDB\https_claude.ai_0.indexeddb.leveldb', 'IndexedDB\https_claude.ai_0.indexeddb.blob')
# config.json 안의 계정 전용 키
$ConfigKeys = @('oauth:tokenCacheV2', 'oauth:tokenCache', 'lastKnownAccountUuid')
$ActiveFile = Join-Path $Store 'active.txt'

function Get-Active { if (Test-Path $ActiveFile) { (Get-Content $ActiveFile -Raw).Trim() } }

function Stop-ClaudeApp {
  if ($NoAppControl) { return }
  $procs = Get-Process -Name claude -ErrorAction SilentlyContinue | Where-Object { $_.Path -like '*WindowsApps*' }
  if (-not $procs) { return }
  Write-Host '앱을 닫는 중...'
  $procs | ForEach-Object { [void]$_.CloseMainWindow() }
  Start-Sleep -Seconds 3
  # 트레이로 숨은 경우 등 남은 프로세스 정리 (앱이 띄운 claude.exe 포함)
  Get-Process -Name claude -ErrorAction SilentlyContinue |
    Where-Object { $_.Path -like '*WindowsApps*' -or $_.Path -like '*Claude-Data*' } |
    Stop-Process -Force -ErrorAction SilentlyContinue
  for ($i = 0; $i -lt 20 -and (Get-Process -Name claude -ErrorAction SilentlyContinue | Where-Object { $_.Path -like '*WindowsApps*' }); $i++) {
    Start-Sleep -Milliseconds 500
  }
  Start-Sleep -Seconds 1   # 쿠키 DB 파일 잠금 해제 대기
}

function Start-ClaudeApp {
  if ($NoAppControl) { return }
  Start-Process explorer.exe "shell:AppsFolder\$AppId"
}

function Read-Config {
  $p = Join-Path $DataDir 'config.json'
  # 콤마: JsonObject 가 파이프라인에서 낱개로 풀리지 않게
  return , [System.Text.Json.Nodes.JsonNode]::Parse((Get-Content $p -Raw -Encoding utf8))
}
function Write-Config($node) {
  $p = Join-Path $DataDir 'config.json'
  $opt = [System.Text.Json.JsonSerializerOptions]::new(); $opt.WriteIndented = $true
  [System.IO.File]::WriteAllText($p, $node.ToJsonString($opt), [System.Text.UTF8Encoding]::new($false))
}

# 현재 로그인 정보를 슬롯으로 복사
function Save-Slot([string]$slot) {
  $final = Join-Path $Store $slot
  $dst = "$final.tmp"   # 임시 폴더에 다 만든 뒤 교체(중간 실패 시 기존 슬롯 보존)
  if (Test-Path $dst) { Remove-Item $dst -Recurse -Force }
  New-Item -ItemType Directory -Force (Join-Path $dst 'files') | Out-Null
  foreach ($it in $Items) {
    $src = Join-Path $DataDir $it
    if (Test-Path $src) {
      $to = Join-Path $dst "files\$it"
      New-Item -ItemType Directory -Force (Split-Path $to) | Out-Null
      Copy-Item $src $to -Recurse -Force
    }
  }
  $cfg = Read-Config; $keep = [System.Text.Json.Nodes.JsonObject]::new()
  foreach ($k in $ConfigKeys) {
    $v = $null
    if ($cfg.TryGetPropertyValue($k, [ref]$v) -and $null -ne $v) { $keep.Add($k, $v.DeepClone()) }
  }
  [System.IO.File]::WriteAllText((Join-Path $dst 'config-keys.json'), $keep.ToJsonString(), [System.Text.UTF8Encoding]::new($false))
  if (Test-Path $final) { Remove-Item $final -Recurse -Force }
  Rename-Item $dst (Split-Path $final -Leaf)
}

# 앱 데이터의 로그인 정보를 지우고, 슬롯이 있으면 그것으로 채움
function Restore-Slot([string]$slot) {
  $src = Join-Path $Store $slot
  # config 먼저(실패하면 파일은 건드리지 않은 상태로 멈춤)
  $cfg = Read-Config
  foreach ($k in $ConfigKeys) { [void]$cfg.Remove($k) }
  $kf = Join-Path $src 'config-keys.json'
  if (Test-Path $kf) {
    $keep = [System.Text.Json.Nodes.JsonNode]::Parse((Get-Content $kf -Raw -Encoding utf8))
    foreach ($p in @($keep)) { if ($null -ne $p.Value) { $cfg.Add($p.Key, $p.Value.DeepClone()) } }
  }
  Write-Config $cfg
  foreach ($it in $Items) {
    $cur = Join-Path $DataDir $it
    if (Test-Path $cur) { Remove-Item $cur -Recurse -Force }
    $from = Join-Path $src "files\$it"
    if (Test-Path $from) {
      New-Item -ItemType Directory -Force (Split-Path $cur) | Out-Null
      Copy-Item $from $cur -Recurse -Force
    }
  }
}

# 최초 1회: 건드리기 전 원본 백업
function Backup-Once {
  if (Get-ChildItem $Store -Directory -Filter '_backup_*' -ErrorAction SilentlyContinue) { return }
  $b = "_backup_$(Get-Date -Format yyyyMMdd-HHmmss)"
  Save-Slot $b
  Copy-Item (Join-Path $DataDir 'config.json') (Join-Path $Store "$b\config.json.orig")
  Write-Host "원본 백업: $(Join-Path $Store $b)"
}

New-Item -ItemType Directory -Force $Store | Out-Null
$active = Get-Active
$slots = Get-ChildItem $Store -Directory | Where-Object Name -notlike '_backup_*' | Select-Object -ExpandProperty Name

switch ($Cmd) {
  'list' {
    if (-not $slots) { Write-Host "저장된 계정 없음. 먼저: claude-account.ps1 save <이름>" }
    foreach ($s in $slots) { Write-Host ("{0} {1}" -f $(if ($s -eq $active) { '*' } else { ' ' }), $s) }
  }
  'save' {
    if (-not $Name) { throw '이름을 주세요. 예: save 회사' }
    Stop-ClaudeApp
    Backup-Once
    Save-Slot $Name
    Set-Content $ActiveFile $Name -Encoding utf8
    Write-Host "저장됨: $Name (현재 계정)"
    Start-ClaudeApp
  }
  'use' {
    if (-not $Name) {
      # 이름 없이 use → 저장된 계정이 둘이면 다른 쪽으로 토글
      $others = @($slots | Where-Object { $_ -ne $active })
      if ($others.Count -ne 1) { throw '이름을 주세요. 예: use 개인' }
      $Name = $others[0]
    }
    if ($Name -eq $active) { Write-Host "이미 $Name 계정입니다."; break }
    Stop-ClaudeApp
    Backup-Once
    if ($active) { Save-Slot $active }   # 갱신된 로그인 정보를 지금 계정 슬롯에 되돌려 저장
    $isNew = -not (Test-Path (Join-Path $Store $Name))
    Restore-Slot $Name
    Set-Content $ActiveFile $Name -Encoding utf8
    if ($isNew) { Write-Host "$Name 은(는) 처음입니다 → 앱에서 그 계정으로 한 번 로그인하세요. 다음 전환 때 자동 저장됩니다." }
    else { Write-Host "전환됨: $Name" }
    Start-ClaudeApp
  }
}
