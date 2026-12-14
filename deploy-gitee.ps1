<#
    推送到 Gitee（同一个仓库内容，多一个远端）
    ---------------------------------------------------------------
    用法（在仓库根目录执行）：
        powershell -ExecutionPolicy Bypass -File .\deploy-gitee.ps1
        powershell -ExecutionPolicy Bypass -File .\deploy-gitee.ps1 -User hqs951641 -Repo htmllog

    前提：Gitee 上已经有这个空仓库（或先导入 GitHub 仓库）。
#>
param(
    [string]$User,
    [string]$Repo = "htmllog",
    [string]$Message
)

$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

if (-not (Test-Path (Join-Path $PSScriptRoot 'index.html'))) {
    throw "没有在仓库根目录找到 index.html。"
}

if (-not $User) {
    Write-Host ""
    Write-Host "你的 Gitee 用户名（网址 gitee.com/ 后面那一段）" -ForegroundColor Cyan
    $User = Read-Host "用户名"
}
if (-not $User -or $User.Trim() -eq '') { throw "用户名不能为空。" }
$User = $User.Trim()

if (-not $Repo) { $Repo = "htmllog" }

$remoteUrl = "https://gitee.com/$User/$Repo.git"
$siteUrl = "https://gitee.com/$User/$Repo"

Write-Host ""
Write-Host "  仓库地址 : $remoteUrl" -ForegroundColor Cyan
Write-Host "  网页地址 : $siteUrl" -ForegroundColor Cyan
Write-Host ""
Write-Host "  如果 Gitee 上还没有这个仓库，先去建（建议用「导入已有仓库」，把 GitHub 那个地址粘进去）：" -ForegroundColor Yellow
Write-Host "      https://gitee.com/projects/new" -ForegroundColor Yellow
Write-Host "      GitHub 源地址：https://github.com/hqs951641/hqs951641.github.io" -ForegroundColor DarkGray
Write-Host ""
$go = Read-Host "建好了或已存在，直接推送？(Y/n)"
if ($go -and $go.Trim().ToLower() -eq 'n') { Write-Host "已取消。"; exit 0 }

# ---------- 提交本地改动 ----------
git add -A
$pending = git status --porcelain
if ($pending) {
    if (-not $Message) { $Message = "docs: 更新日志内容 $(Get-Date -Format 'yyyy-MM-dd HH:mm')" }
    git commit -m $Message | Out-Null
    Write-Host "已提交：$Message" -ForegroundColor Green
}

# ---------- remote ----------
$remotes = @(git remote)
if ($remotes -contains 'gitee') { git remote set-url gitee $remoteUrl }
else { git remote add gitee $remoteUrl }

$branch = (git rev-parse --abbrev-ref HEAD).Trim()

Write-Host ""
Write-Host "正在推送分支 $branch 到 Gitee ..." -ForegroundColor Cyan
Write-Host "（第一次会提示输入 Gitee 用户名和密码 / 私人令牌）" -ForegroundColor DarkGray

git push -u gitee $branch
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "推送失败。常见原因：" -ForegroundColor Yellow
    Write-Host "  1. Gitee 上还没建这个仓库 -> 先去 https://gitee.com/projects/new 建（或导入）" -ForegroundColor Yellow
    Write-Host "  2. 仓库不是空的（建时勾了初始化 README）-> 删掉重建，或先 git pull gitee $branch --rebase" -ForegroundColor Yellow
    Write-Host "  3. 用户名/密码错 -> 密码用 Gitee 登录密码，或用「私人令牌」当密码" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "推送完成。" -ForegroundColor Green
Write-Host ""
Write-Host "交作业就填这个链接：" -ForegroundColor Cyan
Write-Host "  $siteUrl" -ForegroundColor White
Write-Host ""
