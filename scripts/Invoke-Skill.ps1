<#
.SYNOPSIS
PowerShell runner for standalone skill repository uxd-motion-choreography-principles.
#>
[CmdletBinding()]
param(
    [ValidateSet('Info', 'Checklist', 'Template', 'Validate', 'InstallLocal')]
    [string]$Mode = 'Info',
    [string]$Path = '',
    [string]$TargetDir = '.agents/skills/uxd-motion-choreography-principles'
)

$ErrorActionPreference = 'Stop'
$SkillId = '299'
$SkillSlug = 'uxd-motion-choreography-principles'
$RepoUrl = 'https://github.com/vbc-official/uxd-motion-choreography-principles.git'

$RequiredInputs = @(
    @{ Field = 'Component / Flow Inventory'; Detail = 'UI transitions to specify (buttons, tooltips, dropdowns, modals, drawers, page transitions, skeletons).' },
    @{ Field = 'Brand Personality'; Detail = 'Desired feel (snappy/utilitarian SaaS vs. expressive consumer/editorial).' },
    @{ Field = 'Platform & Performance Budget'; Detail = 'Web CSS/Framer Motion, iOS CoreAnimation, or Android; 60fps/120fps targets.' },
    @{ Field = 'Accessibility Baseline'; Detail = 'WCAG 2.2 Motion from Interactions (2.3.3) and prefers-reduced-motion requirements.' }
)
$Checklist = @(
    'Motion token table (durations and cubic-bezier easing curves) mapped to component categories.',
    'Spatial direction and origin rules for modals, drawers, toasts, and popovers.',
    'prefers-reduced-motion fallback specification.',
    'Performance & interruptibility audit confirming transform/opacity-only transitions.'
)

switch ($Mode) {
    'Info' {
        [PSCustomObject]@{
            Id = $SkillId
            Slug = $SkillSlug
            Title = 'Purposeful UI Motion Timing, Easing, and Spatial Continuity'
            Category = 'UI/UX & Design Systems'
            RequiredInputs = $RequiredInputs.Count
            ChecklistItems = $Checklist.Count
            CloneCommand = "git clone $RepoUrl $TargetDir"
        } | Format-List
    }
    'Checklist' {
        for ($i = 0; $i -lt $Checklist.Count; $i++) {
            Write-Output ("{0}. [ ] {1}" -f ($i + 1), $Checklist[$i])
        }
    }
    'Template' {
        $outPath = if ($Path) { $Path } else { "$SkillSlug-input.json" }
        $tpl = [ordered]@{}
        foreach ($item in $RequiredInputs) { $tpl[$item.Field] = '' }
        $tpl | ConvertTo-Json -Depth 4 | Set-Content -Path $outPath -Encoding UTF8
        Write-Output "Created template at $outPath"
    }
    'Validate' {
        if (-not $Path -or -not (Test-Path $Path)) { throw "Provide an existing JSON file via -Path." }
        $payload = Get-Content -Path $Path -Raw -Encoding UTF8 | ConvertFrom-Json
        $missing = @()
        $present = @()
        foreach ($item in $RequiredInputs) {
            $f = $item.Field
            $val = $payload.$f
            if ($null -eq $val -or [string]::IsNullOrWhiteSpace([string]$val)) { $missing += $f } else { $present += $f }
        }
        [PSCustomObject]@{ Skill = $SkillSlug; Ready = ($missing.Count -eq 0); Present = $present; Missing = $missing } | ConvertTo-Json -Depth 4
        if ($missing.Count -gt 0) { exit 2 }
    }
    'InstallLocal' {
        git clone $RepoUrl $TargetDir
    }
}
