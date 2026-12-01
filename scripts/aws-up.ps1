# KubeTravianZ - one-command AWS foundation provisioning
#
# Usage:
#   .\scripts\aws-up.ps1              # provision everything (idempotent)
#   .\scripts\aws-up.ps1 -Teardown    # destroy everything (asks confirm_teardown)
#
# Requires: Docker Desktop running, AWS CLI profile "kubetravianz" configured,
# admin_cidr set in infra/aws/group_vars/all.yml.

param(
    [switch]$Teardown,
    [switch]$Rebuild
)

$ErrorActionPreference = 'Stop'
$Repo   = Split-Path $PSScriptRoot -Parent
$Image  = 'kubetravianz-ansible'

function Write-Step($msg) { Write-Host "`n==> $msg" -ForegroundColor Cyan }

# --- Docker check --------------------------------------------------------------
Write-Step 'Checking Docker'
try { docker info *> $null } catch {
    Write-Host 'Docker not responding, starting Docker Desktop...'
    Start-Process "$env:LOCALAPPDATA\Programs\DockerDesktop\Docker Desktop.exe"
    $deadline = (Get-Date).AddMinutes(3)
    do {
        Start-Sleep -Seconds 5
        try { docker info *> $null; break } catch {}
    } until ((Get-Date) -gt $deadline)
}
docker info *> $null
if (-not $?) { throw 'Docker Desktop did not start in time.' }

# --- Ansible image ---------------------------------------------------------------
if ($Rebuild) { docker build -t $Image -f "$Repo\infra\Dockerfile.ansible" "$Repo\infra" }
docker image inspect $Image *> $null
if (-not $?) {
    Write-Step "Building $Image"
    docker build -t $Image -f "$Repo\infra\Dockerfile.ansible" "$Repo\infra"
}

# --- Run ---------------------------------------------------------------------------
$play = 'aws/site.yml'
$extra = @()
if ($Teardown) {
    $play = 'aws/teardown.yml'
    $extra = @('-e', 'confirm_teardown=yes')
    Write-Host "`nWARNING: this destroys ALL KubeTravianZ AWS resources." -ForegroundColor Red
    $answer = Read-Host 'Type YES to continue'
    if ($answer -ne 'YES') { Write-Host 'Aborted.'; exit 1 }
}

Write-Step "Running $play"
docker run --rm -it `
    -v "${Repo}\infra:/work" `
    -v "${env:USERPROFILE}\.aws:/root/.aws:ro" `
    -v "${env:USERPROFILE}\.ssh:/root/.ssh" `
    -e AWS_PROFILE=kubetravianz `
    -w /work --entrypoint sh `
    $Image -c "cp ansible.cfg /tmp/ansible.cfg && ANSIBLE_CONFIG=/tmp/ansible.cfg ansible-playbook $play $($extra -join ' ')"
