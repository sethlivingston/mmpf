$ErrorActionPreference = "Stop"

# Get runtime selector from first parameter, default to 'both'
$Runtime = if ($args.Count -gt 0) { $args[0] } else { "both" }

# Validate runtime parameter
if ($Runtime -notmatch "^(claude|copilot|both)$") {
    Write-Host "Usage: .\uninstall.ps1 [claude|copilot|both]"
    Write-Host ""
    Write-Host "  claude   Remove from `$env:USERPROFILE\.claude\skills only"
    Write-Host "  copilot  Remove from `$env:USERPROFILE\.copilot\skills only"
    Write-Host "  both     Remove from both locations (default)"
    exit 1
}

function Uninstall-FromDestination {
    param(
        [string]$DestinationName,
        [string]$SkillsDst
    )

    if (-not (Test-Path $SkillsDst)) {
        Write-Host "  $DestinationName: $SkillsDst not found, skipping"
        return
    }

    $skillDirs = @(Get-ChildItem -Path $SkillsDst -Directory -Filter "mmpf-*" -ErrorAction SilentlyContinue)

    if ($skillDirs.Count -eq 0) {
        Write-Host "  No MMPF skills found in $SkillsDst"
        return
    }

    $removed = 0
    $skillDirs | ForEach-Object {
        Remove-Item -Recurse -Force $_.FullName
        Write-Host "  Removed $($_.Name) from $DestinationName"
        $removed++
    }

    Write-Host "Done. $removed MMPF skills removed from $SkillsDst"
}

Write-Host "Uninstalling MMPF skills from runtime: $Runtime"
Write-Host ""

switch ($Runtime) {
    "claude" {
        $ClaudeSkills = Join-Path $env:USERPROFILE ".claude\skills"
        Uninstall-FromDestination "Claude" $ClaudeSkills
    }
    "copilot" {
        $CopilotSkills = Join-Path $env:USERPROFILE ".copilot\skills"
        Uninstall-FromDestination "Copilot" $CopilotSkills
    }
    "both" {
        $ClaudeSkills = Join-Path $env:USERPROFILE ".claude\skills"
        $CopilotSkills = Join-Path $env:USERPROFILE ".copilot\skills"
        Uninstall-FromDestination "Claude" $ClaudeSkills
        Write-Host ""
        Uninstall-FromDestination "Copilot" $CopilotSkills
    }
}
