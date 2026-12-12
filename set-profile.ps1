<#
    填写个人信息（学号 / 专业班级）
    把 0.html 里的学号、专业班级替换成你输入的内容（已有的值也能覆盖）。
    用法：双击 1-填写个人信息.bat
#>
$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

$file = Join-Path $PSScriptRoot '0.html'
if (-not (Test-Path $file)) { throw "找不到 0.html，请把本脚本放在仓库根目录。" }

# HTML 无 BOM 读入
$html = [System.IO.File]::ReadAllText($file, [System.Text.Encoding]::UTF8)

function Esc([string]$s) {
    if ($null -eq $s) { return '' }
    return $s.Replace('&', '&amp;').Replace('<', '&lt;').Replace('>', '&gt;')
}

Write-Host ""
Write-Host "  填写个人信息（直接回车 = 跳过这一项，保持原样）" -ForegroundColor Cyan
Write-Host ""
Write-Host "  当前 0.html 里是：" -ForegroundColor DarkGray
$curSid = [regex]::Match($html, '<dt>学号</dt><dd[^>]*>([^<]*)</dd>').Groups[1].Value
$curCls = [regex]::Match($html, '<dt>专业班级</dt><dd[^>]*>([^<]*)</dd>').Groups[1].Value
Write-Host "      学号     = $curSid" -ForegroundColor DarkGray
Write-Host "      专业班级 = $curCls" -ForegroundColor DarkGray
Write-Host ""

$sid = Read-Host "  新的学号"
$cls = Read-Host "  新的专业班级"

$changed = $false

if ($sid -and $sid.Trim() -ne '') {
    $new = '<dt>学号</dt><dd>' + (Esc $sid.Trim()) + '</dd>'
    $html = [regex]::Replace($html, '<dt>学号</dt><dd[^>]*>[^<]*</dd>', $new)
    $changed = $true
    Write-Host "  学号已写入：$($sid.Trim())" -ForegroundColor Green
}

if ($cls -and $cls.Trim() -ne '') {
    $new2 = '<dt>专业班级</dt><dd>' + (Esc $cls.Trim()) + '</dd>'
    $html = [regex]::Replace($html, '<dt>专业班级</dt><dd[^>]*>[^<]*</dd>', $new2)
    $changed = $true
    Write-Host "  专业班级已写入：$($cls.Trim())" -ForegroundColor Green
}

if ($changed) {
    # HTML 用 UTF-8 无 BOM 保存
    $enc = New-Object System.Text.UTF8Encoding($false)
    [System.IO.File]::WriteAllText($file, $html, $enc)
    Write-Host ""
    Write-Host "  0.html 已更新。刷新浏览器即可看到。" -ForegroundColor Green
    Write-Host "  别忘了再双击一次 2-一键推送到GitHub.bat 同步到线上。" -ForegroundColor DarkGray
} else {
    Write-Host ""
    Write-Host "  没有做任何修改。" -ForegroundColor DarkGray
}
Write-Host ""
