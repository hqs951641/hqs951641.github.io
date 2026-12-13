<#
    HTMLLog 一键推送脚本
    ---------------------------------------------------------------
    用法（在仓库根目录执行）：
        powershell -ExecutionPolicy Bypass -File .\deploy.ps1
        powershell -ExecutionPolicy Bypass -File .\deploy.ps1 -User sunqihan
        powershell -ExecutionPolicy Bypass -File .\deploy.ps1 -User sunqihan -Repo htmllog

    它会做四件事：提交本地改动 → 配好 origin → 推送到当前分支 → 告诉你下一步。
#>
param(
    [string]$User,
    [string]$Repo,
    [string]$Message
)

$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

# ---------- 0. 确认这是本仓库 ----------
if (-not (Test-Path (Join-Path $PSScriptRoot 'index.html'))) {
    throw "没有在仓库根目录找到 index.html，请把本脚本和 index.html 放在同一层。"
}
$isRepo = $false
try {
    git rev-parse --is-inside-work-tree 2>$null | Out-Null
    $isRepo = ($LASTEXITCODE -eq 0)
} catch { $isRepo = $false }
if (-not $isRepo) {
    throw "当前目录不是 Git 仓库。先运行：git init -b main"
}

# ---------- 1. 确认用户名与仓库名 ----------
if (-not $User) {
    Write-Host ""
    Write-Host "你的 GitHub 用户名是什么？（不是显示名，是网址里那个）" -ForegroundColor Cyan
    Write-Host "  例：https://github.com/sunqihan  ->  用户名是 sunqihan" -ForegroundColor DarkGray
    $User = Read-Host "用户名"
}
if (-not $User -or $User.Trim() -eq '') { throw "用户名不能为空。" }
$User = $User.Trim()

if (-not $Repo) { $Repo = "${User}.github.io" }

$remoteUrl = "https://github.com/$User/$Repo.git"
if ($Repo -eq "${User}.github.io") {
    $siteUrl = "https://$User.github.io/"
} else {
    $siteUrl = "https://$User.github.io/$Repo/"
}

Write-Host ""
Write-Host "  仓库地址 : $remoteUrl" -ForegroundColor Cyan
Write-Host "  访问地址 : $siteUrl" -ForegroundColor Cyan
Write-Host ""
Write-Host "  如果 GitHub 上还没有这个仓库，先去建一个【空】仓库：" -ForegroundColor Yellow
Write-Host "      https://github.com/new" -ForegroundColor Yellow
Write-Host "      名字填 $Repo ，不要勾选 README / .gitignore / License" -ForegroundColor Yellow
Write-Host ""
$go = Read-Host "建好了或已存在，直接推送？(Y/n)"
if ($go -and $go.Trim().ToLower() -eq 'n') { Write-Host "已取消。"; exit 0 }

# ---------- 2. 提交邮箱提醒 ----------
$mail = $null
try { $mail = (git config user.email) } catch { $mail = $null }
if ($mail -and $mail -match 'gitee\.com') {
    Write-Host ""
    Write-Host "  提醒：当前提交邮箱是 $mail" -ForegroundColor Yellow
    Write-Host "  它不是 GitHub 邮箱，推上去后提交不会关联到你的账号。想改的话执行：" -ForegroundColor Yellow
    Write-Host '      git config --global user.email "你的GitHub邮箱"' -ForegroundColor DarkGray
    Write-Host ""
}

# ---------- 3. 提交本地改动 ----------
git add -A
$pending = git status --porcelain
if ($pending) {
    if (-not $Message) { $Message = "docs: 更新日志内容 $(Get-Date -Format 'yyyy-MM-dd HH:mm')" }
    git commit -m $Message | Out-Null
    Write-Host "已提交：$Message" -ForegroundColor Green
} else {
    Write-Host "没有需要提交的改动，直接推送。" -ForegroundColor DarkGray
}

# ---------- 4. 配置 remote 并推送 ----------
$remotes = @(git remote)
if ($remotes -contains 'origin') { git remote set-url origin $remoteUrl }
else { git remote add origin $remoteUrl }

$branch = (git rev-parse --abbrev-ref HEAD).Trim()
Write-Host ""
Write-Host "正在推送分支 $branch ..." -ForegroundColor Cyan
Write-Host "（第一次推送会弹出 GitHub 登录窗口，在浏览器里点授权即可）" -ForegroundColor DarkGray
# 推送前先尝试与远端同步：网络不通时跳过，不阻塞
Write-Host "正在检查远端 ..." -ForegroundColor DarkGray
git fetch origin 2>&1 | Out-Null
if ($LASTEXITCODE -eq 0) {
    $behind = 0
    try { $behind = [int](git rev-list --count "$branch..origin/$branch" 2>$null) } catch { $behind = 0 }
    if ($behind -gt 0) {
        Write-Host "远端有 $behind 个新提交，先 rebase 对齐 ..." -ForegroundColor Yellow
        git pull --rebase --autostash origin $branch
        if ($LASTEXITCODE -ne 0) {
            Write-Host "rebase 失败，请把上面的红字发给我。" -ForegroundColor Red
            exit 1
        }
    }
} else {
    Write-Host "连不上 GitHub，跳过同步，直接尝试推送。" -ForegroundColor DarkGray
}

git push -u origin $branch
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "推送失败。若是网络问题（github.com 连不上），等一会儿再双击本脚本即可；" -ForegroundColor Yellow
    Write-Host "若是提示 'remote contains work'，说明远端有新提交，脚本已自动尝试 rebase，失败才会到这里。" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "推送完成。" -ForegroundColor Green
Write-Host ""
Write-Host "接下来只需要做一次 Pages 设置：" -ForegroundColor Cyan
Write-Host "  1. 打开 $remoteUrl/settings/pages"
Write-Host "  2. Source 选 'Deploy from a branch'"
Write-Host "  3. Branch 选 $branch ，目录选 '/ (root)' ，点 Save"
Write-Host "  4. 等 1~2 分钟，访问 $siteUrl"
Write-Host ""
