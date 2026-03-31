#Requires -Version 5.1
<#
.SYNOPSIS
  Envia frontend, backend e/ou docker do monorepo para os repositorios Azure de APLICACAO (nao NVSL_DOCS).

.DESCRIPTION
  O remote "azure" aponta para NVSL_DOCS (documentacao). O deploy em https://nvsl.dev.mdh.gov.br vem de:
    - azure-frontend  -> NVSL_FRONTEND
    - azure-backend   -> NVSL_BACKEND
    - azure-docker    -> NVSL_DOCKER

  O script usa "git subtree split" na pasta escolhida e, por padrao, faz merge com a branch dev remota
  (--allow-unrelated-histories -X ours) para permitir push sem ForcePush.
  Em seguida envia para uma branch no remoto (por padrao feature/sync-monorepo-projeto-final), pois dev costuma
  estar protegida (apenas PR). Abra Pull Request para dev no Azure DevOps apos o push.

.PARAMETER Componente
  All | Frontend | Backend | Docker

.PARAMETER BranchAlvo
  Branch de destino no remoto para frontend e backend (padrao: feature/sync-monorepo-projeto-final).

.PARAMETER BranchDocker
  Branch de destino no azure-docker (padrao: dev).

.PARAMETER SemMergeDev
  Nao mescla dev remoto antes do push (split puro). Usa apenas se souber que o push sera fast-forward.

.PARAMETER StashAlteracoes
  Se houver alteracoes nao commitadas, faz stash no inicio e pop ao final (pode falhar se houver conflito no pop).

.PARAMETER Simulacao
  Apenas exibe os comandos que seriam executados.

.EXAMPLE
  .\push-azure-app.ps1

.EXAMPLE
  .\push-azure-app.ps1 -Componente Frontend -BranchAlvo feature/minha-sincronia

.EXAMPLE
  .\push-azure-app.ps1 -SemMergeDev -Componente Docker
#>
[CmdletBinding()]
param(
    [ValidateSet('All', 'Frontend', 'Backend', 'Docker')]
    [string] $Componente = 'All',

    [string] $BranchAlvo = 'feature/sync-monorepo-projeto-final',

    [string] $BranchDocker = 'dev',

    [switch] $SemMergeDev,

    [switch] $StashAlteracoes,

    [switch] $Simulacao
)

$ErrorActionPreference = 'Stop'
$baseDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $baseDir

function Test-GitRepoRoot {
    if (-not (Test-Path (Join-Path $baseDir '.git'))) {
        throw 'Execute este script na raiz do monorepo NVSL (onde esta a pasta .git).'
    }
    foreach ($p in @('frontend', 'backend', 'docker')) {
        if (-not (Test-Path (Join-Path $baseDir $p))) {
            throw "Pasta obrigatoria nao encontrada: $p"
        }
    }
}

function Get-GitDirty {
    $status = git status --porcelain 2>$null
    return [string]::IsNullOrWhiteSpace($status) -eq $false
}

function Invoke-PushComponent {
    param(
        [string] $Nome,
        [string] $Prefix,
        [string] $Remote,
        [string] $RemoteDevBranch,
        [string] $TargetBranch,
        [string] $SplitBranch,
        [string] $VoltaBranch,
        [bool] $MergeDev,
        [bool] $DryRun
    )

    Write-Host "`n=== $Nome ($Prefix -> $Remote) ===" -ForegroundColor Cyan
    Write-Host "Branch destino: $TargetBranch"

    if ($DryRun) {
        Write-Host "[simulacao] git subtree split --prefix=$Prefix -b $SplitBranch"
        if ($MergeDev) {
            Write-Host "[simulacao] git checkout $SplitBranch"
            Write-Host "[simulacao] git fetch $Remote $RemoteDevBranch"
            Write-Host "[simulacao] git merge $Remote/$RemoteDevBranch --allow-unrelated-histories -X ours -m `"merge: sincronizar dev remoto com export monorepo ($Prefix)`""
        }
        Write-Host "[simulacao] git push $Remote ${SplitBranch}:${TargetBranch}"
        return
    }

    & git subtree split --prefix=$Prefix -b $SplitBranch
    if ($LASTEXITCODE -ne 0) { throw "subtree split falhou: $Prefix" }

    & git checkout $SplitBranch
    if ($LASTEXITCODE -ne 0) { throw "checkout $SplitBranch falhou" }

    try {
        if ($MergeDev) {
            & git fetch $Remote $RemoteDevBranch
            if ($LASTEXITCODE -ne 0) { throw "fetch $Remote $RemoteDevBranch falhou" }

            & git merge "$Remote/$RemoteDevBranch" --allow-unrelated-histories -X ours -m "merge: sincronizar dev remoto com export monorepo ($Prefix)"
            if ($LASTEXITCODE -ne 0) { throw "merge com $Remote/$RemoteDevBranch falhou" }
        }

        & git push $Remote "${SplitBranch}:${TargetBranch}"
        if ($LASTEXITCODE -ne 0) { throw "push para $Remote $TargetBranch falhou" }

        Write-Host "[OK] $Nome enviado para $Remote $TargetBranch" -ForegroundColor Green
    }
    finally {
        & git checkout -q $VoltaBranch 2>$null
        & git branch -D $SplitBranch 2>$null
    }
}

Test-GitRepoRoot

$remotes = git remote 2>$null
foreach ($r in @('azure-frontend', 'azure-backend', 'azure-docker')) {
    if ($remotes -notcontains $r) {
        throw "Remote obrigatorio ausente: $r. Configure com: git remote add $r <url>"
    }
}

$origBranch = git rev-parse --abbrev-ref HEAD
$ts = Get-Date -Format 'yyyyMMddHHmmss'
$stashed = $false

if (Get-GitDirty) {
    if ($Simulacao) {
        Write-Host '[simulacao] Working tree sujo — em execucao real use -StashAlteracoes ou commite antes.' -ForegroundColor Yellow
    }
    elseif ($StashAlteracoes) {
        Write-Host '[stash] Salvando alteracoes locais temporariamente...' -ForegroundColor Yellow
        git stash push -m "push-azure-app $ts"
        $stashed = $true
    }
    else {
        throw 'Working tree com alteracoes nao commitadas. Faca commit, descarte ou use -StashAlteracoes.'
    }
}

try {
    $doFront = $Componente -eq 'All' -or $Componente -eq 'Frontend'
    $doBack = $Componente -eq 'All' -or $Componente -eq 'Backend'
    $doDocker = $Componente -eq 'All' -or $Componente -eq 'Docker'
    $mergeDev = -not $SemMergeDev

    if ($doFront) {
        Invoke-PushComponent -Nome 'Frontend' -Prefix 'frontend' -Remote 'azure-frontend' `
            -RemoteDevBranch 'dev' -TargetBranch $BranchAlvo `
            -SplitBranch "split-azure-fe-$ts" -VoltaBranch $origBranch -MergeDev $mergeDev -DryRun ([bool]$Simulacao)
    }
    if ($doBack) {
        Invoke-PushComponent -Nome 'Backend' -Prefix 'backend' -Remote 'azure-backend' `
            -RemoteDevBranch 'dev' -TargetBranch $BranchAlvo `
            -SplitBranch "split-azure-be-$ts" -VoltaBranch $origBranch -MergeDev $mergeDev -DryRun ([bool]$Simulacao)
    }
    if ($doDocker) {
        Invoke-PushComponent -Nome 'Docker' -Prefix 'docker' -Remote 'azure-docker' `
            -RemoteDevBranch 'dev' -TargetBranch $BranchDocker `
            -SplitBranch "split-azure-dk-$ts" -VoltaBranch $origBranch -MergeDev $mergeDev -DryRun ([bool]$Simulacao)
    }

    if ($Simulacao) {
        Write-Host "`n[simulacao] Nenhuma alteracao foi feita no repositorio." -ForegroundColor Gray
    }
    else {
        Write-Host "`nProximo passo: no Azure DevOps, abra PRs de '$BranchAlvo' (e docker se aplicavel) para 'dev'." -ForegroundColor Cyan
        Write-Host "Lembrete: codigo somente em NVSL_DOCS usa: git push azure <branch>" -ForegroundColor DarkGray
    }
}
finally {
    & git checkout -q $origBranch 2>$null
    if ($stashed) {
        Write-Host '[stash] Restaurando alteracoes locais...' -ForegroundColor Yellow
        & git stash pop
    }
}
