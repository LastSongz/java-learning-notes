# Run from either Windows workstation. Keep the handoff separate from other notes.
param(
    [Parameter(Mandatory = $true, Position = 0)]
    [ValidateSet('Start', 'Save')]
    [string]$Action,
    [switch]$IncludeMarket
)

$ErrorActionPreference = 'Stop'
$branch = 'codex/learning'
$remoteRef = "refs/heads/$branch"
$trackingRef = "refs/remotes/origin/$branch"
$progress = 'codex-handoffs/resume-2027-04.md'
$market = 'output/成都招聘样本-2026-12.md'

function Invoke-ResumeGit {
    & git @args
    if ($LASTEXITCODE -ne 0) {
        throw "Git $($args[0]) 未成功。保留本机文件和提交，请先检查 git status 和远端状态。"
    }
}

Push-Location -LiteralPath (Split-Path -Parent $PSScriptRoot)
try {
    if ((Invoke-ResumeGit branch --show-current) -ne $branch) {
        throw "请在 $branch 分支运行。当前分支未更改。"
    }
    $urls = @(Invoke-ResumeGit remote get-url origin) + @(Invoke-ResumeGit remote get-url --push --all origin)
    foreach ($url in $urls) {
        if ($url -notmatch '^(https://github[.]com/|git@github[.]com:|ssh://git@github[.]com/)LastSongz/java-learning-notes([.]git)?/?$') {
            throw 'origin 不是预期的 GitHub 仓库，请核对远端。'
        }
    }
    foreach ($state in 'MERGE_HEAD', 'CHERRY_PICK_HEAD', 'REVERT_HEAD', 'rebase-merge', 'rebase-apply') {
        if (Test-Path -LiteralPath (Invoke-ResumeGit rev-parse --git-path $state)) {
            throw '有其他 Git 操作尚未完成。请先检查 git status。'
        }
    }

    Invoke-ResumeGit fetch --no-tags origin "${remoteRef}:$trackingRef"
    $local = Invoke-ResumeGit rev-parse HEAD
    $remote = Invoke-ResumeGit rev-parse $trackingRef
    if ($local -ne $remote) {
        if ($Action -eq 'Save') {
            throw '本机与远端提交不同。请先核对 git log --left-right --oneline HEAD...origin/codex/learning，避免覆盖进度或推送无关提交。'
        }
        & git merge-base --is-ancestor $local $remote
        if ($LASTEXITCODE -ne 0) {
            throw '本机存在未推送的提交、两端分叉或历史不足。请比较两边的提交后再继续。'
        }
        Invoke-ResumeGit merge --ff-only --no-autostash $remote
    }

    if ($Action -eq 'Start') {
        if (Invoke-ResumeGit status --porcelain -- $progress $market) {
            Write-Warning '本机有尚未提交的求职内容，请在接续前核对差异。'
        }
        Write-Output "已核对远端 $($remote.Substring(0, 8))。请读取 $progress"
        return
    }

    $paths = @($progress)
    if ($IncludeMarket) { $paths += $market }
    foreach ($path in $paths) {
        Invoke-ResumeGit ls-files --error-unmatch -- $path | Out-Null
        if (-not (Test-Path -LiteralPath $path -PathType Leaf) -or (Get-Item -LiteralPath $path).Length -eq 0) {
            throw "不自动提交缺失或空白文件 $path"
        }
    }
    if (Invoke-ResumeGit diff --cached --name-only -- $paths) {
        throw '目标文件已有手动暂存的改动。请先核对暂存内容。'
    }
    if (Invoke-ResumeGit diff --name-only -- $paths) {
        Invoke-ResumeGit diff --check -- $paths
        Invoke-ResumeGit commit --only -m 'docs: sync resume progress' -- $paths
        $local = Invoke-ResumeGit rev-parse HEAD
        Invoke-ResumeGit push --no-follow-tags origin "${local}:$remoteRef"
    }
    $published = Invoke-ResumeGit ls-remote --exit-code origin $remoteRef
    if (($published -split '\s+')[0] -ne $local) {
        throw '远端提交与本机不一致，请保留本机提交并检查两端进度。'
    }
    Write-Output "求职进度已核对，远端与本机一致 $($local.Substring(0, 8))。"
}
finally {
    Pop-Location
}
