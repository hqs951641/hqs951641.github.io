<#
    用「私人令牌」直接推送到 Gitee（绕过 2FA / 凭据缓存）
    ---------------------------------------------------------------
    为什么需要这个：
      Gitee 账号开了双重验证（2FA）时，HTTPS 推送不接受登录密码，
      必须用「私人令牌」当密码。而且第一次输错后，Windows 凭据管理器
      会缓存那个错误密码，之后再跑也不会重新询问。
      本脚本不依赖凭据管理器：令牌只在本次命令里用一次，不写入 .git/config。

    用法：双击 6-用令牌推送.bat
#>
param(
    [string]$User = "sqhsunqihan",
    [string]$Repo = "hqs-htmllog"
)

$ErrorActionPreference = 'Stop'

$publish = Join-Path (Split-Path $PSScriptRoot -Parent) 'htmllog-gitee'
if (-not (Test-Path $publish)) { throw "找不到发布目录：$publish（先跑一次 5-推送到Gitee(只含站点).bat）" }
Set-Location -Path $publish

Write-Host ""
Write-Host "  Gitee 开了双重验证，需要「私人令牌」代替密码。" -ForegroundColor Cyan
Write-Host "  生成地址：" -ForegroundColor DarkGray
Write-Host "    https://gitee.com/profile/personal_access_tokens/new" -ForegroundColor White
Write-Host "  权限只要勾 projects，有效期 7 天即可。" -ForegroundColor DarkGray
Write-Host ""

$sec = Read-Host "  粘贴令牌（输入时不显示，粘贴后回车）" -AsSecureString
$bstr = [Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec)
try {
    $token = [Runtime.InteropServices.Marshal]::PtrToStringAuto($bstr)
} finally {
    [Runtime.InteropServices.Marshal]::ZeroFreeBSTR($bstr)
}

if (-not $token -or $token.Trim() -eq '') { throw "令牌不能为空。" }
$token = $token.Trim()

# 清掉可能缓存的错误密码（没有就忽略）。不改动全局 git 配置。
cmdkey /delete:git:https://gitee.com 2>$null | Out-Null

$branch = (git rev-parse --abbrev-ref HEAD).Trim()
$plainUrl = "https://gitee.com/$User/$Repo.git"
$authUrl = "https://$User`:$token@gitee.com/$User/$Repo.git"

# 远端保持"干净地址"，令牌只在下面这条命令里出现一次
$remotes = @(git remote)
if ($remotes -contains 'gitee') { git remote set-url gitee $plainUrl }
else { git remote add gitee $plainUrl }

Write-Host ""
Write-Host "正在推送 $branch（强制覆盖远端）..." -ForegroundColor Cyan
git push --force $authUrl $branch
if ($LASTEXITCODE -ne 0) {
    Write-Host ""
    Write-Host "推送失败。检查：" -ForegroundColor Red
    Write-Host "  1. 令牌是否复制完整（不要带空格）" -ForegroundColor Yellow
    Write-Host "  2. 令牌权限是否勾了 projects" -ForegroundColor Yellow
    Write-Host "  3. 仓库名是否 hqs-htmllog" -ForegroundColor Yellow
    exit 1
}

Write-Host ""
Write-Host "完成！交作业填这个链接：" -ForegroundColor Green
Write-Host "  https://gitee.com/$User/$Repo" -ForegroundColor White
Write-Host ""
Write-Host "提示：去刚才那个令牌页面把它删掉（已经不需要了）。" -ForegroundColor DarkGray
Write-Host ""
