# KubeTravianZ - register nightly stop / morning start as Windows scheduled tasks.
#
#   .\scripts\aws-schedule.ps1            # register (22:00 stop, 08:00 start)
#   .\scripts\aws-schedule.ps1 -Remove    # remove the tasks
#
# Alternative for AWS-side scheduling (survives laptop sleep): the EventBridge
# Scheduler role in infra/aws/roles/schedule (schedule_enabled in group_vars).

param([switch]$Remove)

$stopTask  = 'KubeTravianZ-nightly-stop'
$startTask = 'KubeTravianZ-morning-start'
$ps1       = Join-Path (Split-Path $PSScriptRoot -Parent) 'scripts\aws-up.ps1'

if ($Remove) {
    Unregister-ScheduledTask -TaskName $stopTask  -Confirm:$false -ErrorAction SilentlyContinue
    Unregister-ScheduledTask -TaskName $startTask -Confirm:$false -ErrorAction SilentlyContinue
    Write-Host 'Removed.'
    exit 0
}

$action = { param($mode) New-ScheduledTaskAction -Execute 'powershell.exe' `
    -Argument "-NoProfile -ExecutionPolicy Bypass -File `"$ps1`" $mode" }

Register-ScheduledTask -TaskName $stopTask  -Action (& $action '-Stop')  -Trigger (New-ScheduledTaskTrigger -Daily -At '22:00') -Force | Out-Null
Register-ScheduledTask -TaskName $startTask -Action (& $action '-Start') -Trigger (New-ScheduledTaskTrigger -Daily -At '08:00') -Force | Out-Null

Write-Host "Registered: $stopTask (22:00), $startTask (08:00)"
Write-Host 'Note: laptop must be awake at those times. The EventBridge schedule (infra/aws/roles/schedule) is the cloud-side equivalent.'
