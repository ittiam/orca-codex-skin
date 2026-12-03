$ErrorActionPreference = 'Stop'

$resources = Join-Path $env:LOCALAPPDATA 'Programs\orca\resources'
$asar = Join-Path $resources 'app.asar'
$assets = Join-Path $resources 'app.asar.unpacked\out\renderer\assets'
$css = Get-ChildItem $assets -Filter 'client-*.css' | Sort-Object LastWriteTime -Descending | Select-Object -First 1
if (-not $css) { throw "未找到 Orca 主样式文件: $assets\client-*.css" }

$block = Get-Content (Join-Path $PSScriptRoot 'native-chat-composer.css') -Raw
$start = '/* meadow-forest-night:chat-composer:start'
$end = '/* meadow-forest-night:chat-composer:end */'
$bytes = [IO.File]::ReadAllBytes($css.FullName)
$originalLength = $bytes.Length
$text = [Text.Encoding]::UTF8.GetString($bytes)

if ($text.Contains($start)) {
    $text = [regex]::Replace($text, '(?s)' + [regex]::Escape($start) + '.*?' + [regex]::Escape($end), $block.TrimEnd())
} else {
    $backup = "$($css.FullName).meadow-forest-night.bak"
    if (-not (Test-Path $backup)) { Copy-Item -LiteralPath $css.FullName -Destination $backup }
    $text = $text.TrimEnd() + "`n" + $block.TrimEnd()
}

$patched = [Text.Encoding]::UTF8.GetBytes($text.TrimEnd())
if ($patched.Length -gt $originalLength) {
    throw "补丁后的 CSS 比原文件长 $($patched.Length - $originalLength) 字节；Orca 的 asar 头按原长度校验，请先精简 native-chat-composer.css。"
}
if ($patched.Length -lt $originalLength) {
    $padded = New-Object byte[] $originalLength
    [Array]::Copy($patched, 0, $padded, 0, $patched.Length)
    for ($i = $patched.Length; $i -lt $originalLength; $i++) { $padded[$i] = 0x20 }
    $patched = $padded
}
[IO.File]::WriteAllBytes($css.FullName, $patched)
Write-Host "已写入对话输入框样式: $($css.FullName)" -ForegroundColor Green

# Orca 以 app.asar 头的 integrity 校验 unpacked 文件；不同步哈希会继续加载旧缓存。
$sha = [Security.Cryptography.SHA256]::Create()
try {
    $newHash = ([BitConverter]::ToString($sha.ComputeHash($patched))).Replace('-', '').ToLowerInvariant()
} finally {
    $sha.Dispose()
}

$asarBackup = "$asar.meadow-forest-night.bak"
if (-not (Test-Path $asarBackup)) { Copy-Item -LiteralPath $asar -Destination $asarBackup }

$asarBytes = [IO.File]::ReadAllBytes($asar)
$jsonLength = [BitConverter]::ToUInt32($asarBytes, 12)
$headerText = [Text.Encoding]::UTF8.GetString($asarBytes, 16, $jsonLength)
$header = $headerText | ConvertFrom-Json -AsHashtable
$entry = $header.files.out.files.renderer.files.assets.files[$css.Name]
if (-not $entry -or -not $entry.integrity) {
    throw "app.asar 头中未找到 $($css.Name) 的 integrity 记录"
}
if ($entry.integrity.blocks.Count -ne 1) {
    throw "预期 $($css.Name) 只有一个 integrity block，实际 $($entry.integrity.blocks.Count) 个"
}

$oldHash = $entry.integrity.hash
if ($oldHash -ne $newHash) {
    $headerText = $headerText.Replace($oldHash, $newHash)
    $headerBytes = [Text.Encoding]::UTF8.GetBytes($headerText)
    if ($headerBytes.Length -ne $jsonLength) { throw 'app.asar 头长度变化，拒绝写入' }
    [Array]::Copy($headerBytes, 0, $asarBytes, 16, $jsonLength)
    $stream = [IO.File]::Open($asar, [IO.FileMode]::Open, [IO.FileAccess]::ReadWrite, [IO.FileShare]::ReadWrite)
    try {
        $stream.Seek(16, [IO.SeekOrigin]::Begin) | Out-Null
        $stream.Write($asarBytes, 16, $jsonLength)
    } finally {
        $stream.Dispose()
    }
    Write-Host "已同步 app.asar 完整性哈希: $newHash" -ForegroundColor Green
} else {
    Write-Host 'app.asar 完整性哈希已是最新。'
}

Write-Host 'Orca 已运行时需重载窗口（Ctrl+R）才会生效。'
