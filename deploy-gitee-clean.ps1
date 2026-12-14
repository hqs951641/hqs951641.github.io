<#
    生成「发布版」并推送到 Gitee
    ---------------------------------------------------------------
    只保留老师需要看的：
        index.html、0.html … 13.html、assets/、files/、projects/
    去掉开发工具与说明：
        *.bat、*.ps1、README.md、TODO.md、怎么改.md、.gitignore、.gitattributes

    用法：
        双击 5-推送到Gitee.bat
    或：
        powershell -ExecutionPolicy Bypass -File .\deploy-gitee-clean.ps1
        powershell -ExecutionPolicy Bypass -File .\deploy-gitee-clean.ps1 -NoPush
#>
param(
    [string]$User = "sqhsunqihan",
    [string]$Repo = "hqs-htmllog",
    [switch]$NoPush
)

$ErrorActionPreference = 'Stop'
$src = $PSScriptRoot
Set-Location -Path $src

if (-not (Test-Path (Join-Path $src 'index.html'))) { throw "没有在仓库根目录找到 index.html。" }

$pub = Join-Path (Split-Path $src -Parent) 'htmllog-gitee'

# ---------- 1. 重建发布目录（保留 .git） ----------
if (Test-Path $pub) {
    Get-ChildItem -LiteralPath $pub -Force | Where-Object { $_.Name -ne '.git' } | ForEach-Object {
        Remove-Item -LiteralPath $_.FullName -Recurse -Force
    }
} else {
    New-Item -ItemType Directory -Path $pub | Out-Null
}

# ---------- 2. 只复制该给老师看的部分 ----------
Copy-Item -LiteralPath (Join-Path $src 'index.html') -Destination $pub -Force
Get-ChildItem -LiteralPath $src -Filter '*.html' | Where-Object { $_.Name -match '^\d+\.html$' } |
    ForEach-Object { Copy-Item -LiteralPath $_.FullName -Destination $pub -Force }
foreach ($d in 'assets', 'files', 'projects') {
    $p = Join-Path $src $d
    if (Test-Path $p) { Copy-Item -LiteralPath $p -Destination $pub -Recurse -Force }
}

# 发布版里不保留任何说明文件与工具残留
#   *.md、无扩展名的 README、PlatformIO 的 .piopm、第三方库里的 .gitattributes
Get-ChildItem -LiteralPath $pub -Recurse -File |
    Where-Object {
        $_.FullName -notmatch '\\\.git\\' -and
        ($_.Extension -eq '.md' -or $_.Name -eq 'README' -or $_.Extension -eq '.piopm' -or
         ($_.Name -eq '.gitattributes' -and $_.DirectoryName -ne $pub))
    } |
    Remove-Item -Force

$files = Get-ChildItem -LiteralPath $pub -Recurse -File | Where-Object { $_.FullName -notmatch '\\\.git\\' }
$mb = [math]::Round((($files | Measure-Object Length -Sum).Sum) / 1MB, 1)
Write-Host ""
Write-Host "发布目录：$pub" -ForegroundColor Cyan
Write-Host ("包含 {0} 个文件，{1} MB" -f $files.Count, $mb) -ForegroundColor Cyan
Write-Host "  保留：index.html + 0~13.html + assets/ + files/ + projects/" -ForegroundColor DarkGray
Write-Host "  去掉：*.bat、*.ps1、README.md、TODO.md、怎么改.md、.gitignore、LICENSE" -ForegroundColor DarkGray
Write-Host ""

if ($NoPush) { Write-Host "只生成，不推送（-NoPush）。"; exit 0 }

# ---------- 3. 用户与仓库 ----------
if (-not $User) {
    Write-Host "你的 Gitee 用户名（网址 gitee.com/ 后面那一段）" -ForegroundColor Yellow
    $User = Read-Host "用户名"
}
if (-not $User -or $User.Trim() -eq '') { throw "用户名不能为空。" }
$User = $User.Trim()
if (-not $Repo) { $Repo = "htmllog" }

$remoteUrl = "https://gitee.com/$User/$Repo.git"
Write-Host "目标仓库：$remoteUrl" -ForegroundColor Cyan
Write-Host "（Gitee 上请先建一个【空】的公开仓库，三个初始化选项都不要勾）" -ForegroundColor DarkGray
Write-Host ""

# ---------- 4. 在发布目录里提交 ----------
Set-Location -Path $pub
if (-not (Test-Path (Join-Path $pub '.git'))) {
    git init -b main | Out-Null
}
@'
* text=auto eol=lf
*.png binary
*.jpg binary
*.pdf binary
*.3mf binary
*.xlsx binary
'@ | Set-Content -Path (Join-Path $pub '.gitattributes') -Encoding ASCII

git add -A
$pending = git status --porcelain
if ($pending) {
    git commit -m "docs: HTMLLog 提交版（$(Get-Date -Format 'yyyy-MM-dd HH:mm')）" | Out-Null
    Write-Host "已提交发布版。" -ForegroundColor Green
} else {
    Write-Host "发布版没有变化。" -ForegroundColor DarkGray
}

$branch = (git rev-parse --abbrev-ref HEAD).Trim()

# ---------- 5. 推送 ----------
$remotes = @(git remote)
if ($remotes -contains 'gitee') { git remote set-url gitee $remoteUrl }
else { git remote add gitee $remoteUrl }

Write-Host "正在推送 ..." -ForegroundColor Cyan
git push -u gitee $branch
if ($LASTEXITCODE -ne 0) {
    Write-Host "普通推送失败，尝试强制覆盖（Gitee 仓库里可能已有导入的旧内容）..." -ForegroundColor Yellow
    git push -u gitee $branch --force
    if ($LASTEXITCODE -ne 0) {
        Write-Host ""
        Write-Host "推送失败。检查：" -ForegroundColor Red
        Write-Host "  1. Gitee 上有没有建这个仓库、是不是公开" -ForegroundColor Yellow
        Write-Host "  2. 用户名和密码/令牌对不对" -ForegroundColor Yellow
        exit 1
    }
}

Write-Host ""
Write-Host "完成。交作业填这个链接：" -ForegroundColor Green
Write-Host "  https://gitee.com/$User/$Repo" -ForegroundColor White
Write-Host ""
Set-Location -Path $src
