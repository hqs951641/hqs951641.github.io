<#
    HTMLLog 一键推送脚本
    ---------------------------------------------------------------
    用法（在仓库根目录执行）：
        powershell -ExecutionPolicy Bypass -File .\deploy.ps1
        powershell -ExecutionPolicy Bypass -File .\deploy.ps1 -User sunqihan
        powershell -ExecutionPolicy Bypass -File .\deploy.ps1 -User sunqihan -Repo htmllog

    它会做四件事：提交本地改动 → 配好 origin → 推送到 main → 打印访问地址。
#>
param(
    [string]$User,
    [string]$Repo,
    [string]$Message
)

$ErrorActionPreference = 'Stop'
Set-Location -Path $PSScriptRoot

# ---------- 1. 确认用户名与仓库名 ----------
if (-not $User) {
    Write-Host ""
    Write-Host "你的 GitHub 用户名是什么？（不是显示名，是 URL 里那个）" -ForegroundColor Cyan
    Write-Host "例如 https://github.com/sunqihan  ->  用户名是 sunqihan" -ForegroundColor DarkGray
    $User = Read-Host "用户名"
}
if (-not $User -or $User.Trim() -eq '') { throw "用户名不能为空。" }
$User = $User.Trim()

if (-not $Repo) {
    $Repo = "$User.github.io"
}

$remoteUrl = "https://github.com/$User/$Repo.git"
$siteUrl = if ($Repo -eq "$User.github.io") { "https://$User.github.io/" } else { "https://$User.github.io/$Repo/" }

Write-Host ""
Write-Host "  仓库地址 : $remoteUrl" -ForegroundColor Cyan
Write-Host "  访问地址 : $siteUrl" -ForegroundColor Cyan
Write-Host ""
Write-Host "  如果 GitHub 上还没有这个仓库，先去建一个【空】仓库：" -ForegroundColor Yellow
Write-Host "      https://github.com/new   （名字填 $Repo，不要勾 README / .gitignore / License）" -ForegroundColor Yellow
Write-Host ""
$go = Read-Host "建好了/已存在，直接推送？(Y/n)"
if ($go -and $go.Trim().ToLower() -eq 'n') { Write-Host "已取消。"; exit 0 }

# ---------- 2. 提交邮箱提醒 ----------
$mail = (git config user.email) 2>$null
if ($mail -and $mail -match 'gitee\.com') {
    Write-Host ""
    Write-Host "  提醒：当前提交邮箱是 $mail" -ForegroundColor Yellow
    Write-Host "  它不是 GitHub 邮箱，推上去后提交不会关联到你的账号。想改的话：" -ForegroundColor Yellow
    Write-Host "      git config --global user.email `"你的GitHub邮箱`"" -ForegroundColor DarkGray
    Write-Host ""
}

# ---------- 3. 提交本地改动 ----------
git add -A
$pending = git status --porcelain
if ($pending) {
    if (-not $Message) {
        $Message = "docs: 更新日志内容 $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
    }
    git commit -m $Message | Out-Null
    Write-Host "已提交：$Message" -ForegroundColor Green
}
else {
    Write-Host "没有需要提交的改动，直接推送。" -ForegroundColor DarkGray
}

# ---------- 4. 配置 remote 并推送 ----------
$remotes = @(git remote)
if ($remotes -contains 'origin') {
    git remote set-url origin $remoteUrl
}
else {
    git remote add origin $remoteUrl
}

$branch = (git rev-parse --abbrev-ref HEAD).Trim()
Write-Host "正在推送分支 $branch ..." -ForegroundColor Cyan
git push -u origin $branch

Write-Host ""
Write-Host "推送完成。" -ForegroundColor Green
Write-Host "接下来（只需做一次）：" -ForegroundColor Cyan
Write-Host "  1. 打开 $remoteUrl/settings/pages"
Write-Host "  2. Source 选 'Deploy from a branch'"
Write-Host "  3. Branch 选 '$branch'，目录选 '/ (root)'，点 Save"
Write-Host "  4. 等 1~2 分钟，访问 $siteUrl"
Write-Host ""
