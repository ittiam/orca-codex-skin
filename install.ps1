$ErrorActionPreference = 'Stop'

$orca = Join-Path $env:LOCALAPPDATA 'Programs\orca\resources\bin\orca.exe'
if (-not (Test-Path $orca)) { throw "未找到 Orca CLI: $orca" }

& $orca plugin validate $PSScriptRoot | Out-Null
if ($LASTEXITCODE -ne 0) { throw '插件校验未通过' }

$out = & $orca plugin install $PSScriptRoot 2>&1 | Out-String
Write-Host $out.Trim()
# 内容与已装版本一致时 install 返回非 0 并提示 Nothing changed，这不是失败
if ($LASTEXITCODE -ne 0 -and $out -notmatch 'Nothing changed') { throw '安装失败，见上方输出' }

& $orca plugin dev reload 2>&1 | ForEach-Object { Write-Host $_ }

& (Join-Path $PSScriptRoot 'patch-orca-chat.ps1')

Write-Host ''
Write-Host '完成。到 设置 → 外观 → 主题 选「草墨石砚」「幽林深色」，终端主题在 设置 → 终端 → 主题 选同名项。' -ForegroundColor Green
