<#
    填写个人信息（学号 / 专业班级）
    把 0.html 里的「待填写」替换成真实内容。
    用法：双击 1-填写个人信息.bat
#>
$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

$file = Join-Path $PSScriptRoot '0.html'
if (-not (Test-Path $file)) { throw "找不到 0.html，请把本脚本放在仓库根目录。" }

$html = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

function Esc([string]$s) {
    if ($null -eq $s) { return '' }
    return $s.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;')
}

Write-Host ""
Write-Host "  填写个人信息（直接回车表示跳过，保持原样）" -ForegroundColor Cyan
Write-Host ""

$sid = Read-Host "  学号"
$cls = Read-Host "  专业班级（例：电气 2026-3 班）"

$changed = $false

if ($sid -and $sid.Trim() -ne '') {
    $old = '<dt>学号</dt><dd class="muted">待填写</dd>'
    if ($html.Contains($old)) {
        $html = $html.Replace($old, '<dt>学号</dt><dd>' + (Esc $sid.Trim()) + '</dd>')
        $changed = $true
        Write-Host "  学号已写入：$($sid.Trim())" -ForegroundColor Green
    } else {
        Write-Host "  学号那一行不是默认的「待填写」，跳过（可能已经填过了）。" -ForegroundColor Yellow
    }
}

if ($cls -and $cls.Trim() -ne '') {
    $old2 = '<dt>专业班级</dt><dd class="muted">待填写</dd>'
    if ($html.Contains($old2)) {
        $html = $html.Replace($old2, '<dt>专业班级</dt><dd>' + (Esc $cls.Trim()) + '</dd>')
        $changed = $true
        Write-Host "  专业班级已写入：$($cls.Trim())" -ForegroundColor Green
    } else {
        Write-Host "  专业班级那一行不是默认的「待填写」，跳过。" -ForegroundColor Yellow
    }
}

if ($changed) {
    # HTML 用 UTF-8 无 BOM 保存
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($file, $html, $enc)
    Write-Host ""
    Write-Host "  0.html 已更新。刷新浏览器即可看到。" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "  没有做任何修改。" -ForegroundColor DarkGray
}
Write-Host ""
