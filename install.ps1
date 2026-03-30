# AI Orchestration Framework — PowerShell Installer
# Usage: .\install.ps1 [-TargetDir <path>] [-Force] [-Prefix <PROJECT_PREFIX>]
# Example: .\install.ps1 -TargetDir C:\Projects\my-app -Prefix MYPROJ
[CmdletBinding()]
param(
    [string]$TargetDir = ".",
    [switch]$Force,
    [string]$Prefix = "PROJ"
)

$ErrorActionPreference = "Stop"
$FRAMEWORK_DIR = $PSScriptRoot

function Write-Step($msg) { Write-Host "  → $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "  ✅ $msg" -ForegroundColor Green }
function Write-Warn($msg) { Write-Host "  ⚠  $msg" -ForegroundColor Yellow }
function Write-Err($msg)  { Write-Host "  ❌ $msg" -ForegroundColor Red }

$Target = Resolve-Path $TargetDir -ErrorAction SilentlyContinue
if (-not $Target) {
    New-Item -ItemType Directory -Path $TargetDir -Force | Out-Null
    $Target = Resolve-Path $TargetDir
}
$Target = $Target.Path

Write-Host ""
Write-Host "━━━ AI Orchestration Framework Installer ━━━" -ForegroundColor Magenta
Write-Host "Framework source : $FRAMEWORK_DIR"
Write-Host "Install target   : $Target"
Write-Host "Project prefix   : $Prefix"
Write-Host "Force overwrite  : $Force"
Write-Host ""

# Files to copy: source relative path → destination relative path
$fileMappings = @(
    @{ Src = "CLAUDE.md";                                     Dst = "CLAUDE.md" },
    @{ Src = "AGENTS.md";                                     Dst = "AGENTS.md" },
    @{ Src = ".gemini\GEMINI.md";                             Dst = ".gemini\GEMINI.md" },
    @{ Src = ".claude\hooks.json";                            Dst = ".claude\hooks.json" },
    @{ Src = ".claude\skills\handoff-codex.md";               Dst = ".claude\skills\handoff-codex.md" },
    @{ Src = ".claude\skills\audit-gemini.md";                Dst = ".claude\skills\audit-gemini.md" },
    @{ Src = ".claude\skills\update-memory.md";               Dst = ".claude\skills\update-memory.md" },
    @{ Src = ".claude\skills\incorporate-audit.md";           Dst = ".claude\skills\incorporate-audit.md" },
    @{ Src = "docs\ai-memory\active-task.md";                 Dst = "docs\ai-memory\active-task.md" },
    @{ Src = "docs\ai-memory\worklog.md";                     Dst = "docs\ai-memory\worklog.md" },
    @{ Src = "docs\ai-memory\decisions.md";                   Dst = "docs\ai-memory\decisions.md" },
    @{ Src = "docs\ai-memory\LOCK.json";                      Dst = "docs\ai-memory\LOCK.json" },
    @{ Src = "docs\ai-memory\_handoffs\TEMPLATE\claude_to_codex.md";  Dst = "docs\ai-memory\_handoffs\TEMPLATE\claude_to_codex.md" },
    @{ Src = "docs\ai-memory\_handoffs\TEMPLATE\audit_packet.md";     Dst = "docs\ai-memory\_handoffs\TEMPLATE\audit_packet.md" },
    @{ Src = "docs\ai-memory\_inbox\codex\TASK_ID-result.md.template"; Dst = "docs\ai-memory\_inbox\codex\TASK_ID-result.md.template" },
    @{ Src = "docs\ai-memory\_inbox\gemini\TASK_ID-audit.md.template"; Dst = "docs\ai-memory\_inbox\gemini\TASK_ID-audit.md.template" },
    @{ Src = "docs\gemini-audit-prompt.md";                   Dst = "docs\gemini-audit-prompt.md" },
    @{ Src = "scripts\ai\pre_handoff.sh";                     Dst = "scripts\ai\pre_handoff.sh" },
    @{ Src = "scripts\ai\check_scope.py";                     Dst = "scripts\ai\check_scope.py" },
    @{ Src = "scripts\ai\validate_lock.py";                   Dst = "scripts\ai\validate_lock.py" },
    @{ Src = "scripts\ai\validate_active_task.py";            Dst = "scripts\ai\validate_active_task.py" },
    @{ Src = "scripts\ai\task_id.py";                         Dst = "scripts\ai\task_id.py" },
    @{ Src = "scripts\ai\generate_handoff.sh";                Dst = "scripts\ai\generate_handoff.sh" },
    @{ Src = "scripts\ai\init_task.sh";                       Dst = "scripts\ai\init_task.sh" },
    @{ Src = "scripts\ai\guard_memory.py";                    Dst = "scripts\ai\guard_memory.py" },
    @{ Src = ".github\workflows\ai-guardrails.yml";           Dst = ".github\workflows\ai-guardrails.yml" }
)

$copied = 0; $skipped = 0; $errors = 0

foreach ($map in $fileMappings) {
    $srcPath = Join-Path $FRAMEWORK_DIR $map.Src
    $dstPath = Join-Path $Target $map.Dst
    $dstDir  = Split-Path $dstPath -Parent

    if (-not (Test-Path $srcPath)) {
        Write-Warn "Source not found, skipping: $($map.Src)"
        continue
    }
    if ((Test-Path $dstPath) -and -not $Force) {
        Write-Warn "Already exists (skipping): $($map.Dst)"
        $skipped++
        continue
    }

    try {
        if (-not (Test-Path $dstDir)) {
            New-Item -ItemType Directory -Path $dstDir -Force | Out-Null
        }
        Copy-Item -Path $srcPath -Destination $dstPath -Force
        Write-Step $map.Dst
        $copied++
    } catch {
        Write-Err "Failed to copy $($map.Src): $_"
        $errors++
    }
}

# .gitignore — append AI framework entries if needed
$gitignorePath = Join-Path $Target ".gitignore"
$gitignoreEntries = @(
    "# AI Orchestration Framework",
    "docs/ai-memory/_handoffs/*/diff.patch",
    "docs/ai-memory/_handoffs/*/checks.log"
)
$existingContent = if (Test-Path $gitignorePath) { Get-Content $gitignorePath -Raw } else { "" }
$entriesToAdd = $gitignoreEntries | Where-Object { $existingContent -notmatch [regex]::Escape($_) }
if ($entriesToAdd.Count -gt 0) {
    Add-Content -Path $gitignorePath -Value ("`n" + ($entriesToAdd -join "`n"))
    Write-Step ".gitignore (updated with AI framework entries)"
    $copied++
}

Write-Host ""
Write-Host "━━━ Install complete ━━━" -ForegroundColor Magenta
Write-Ok "$copied file(s) installed"
if ($skipped -gt 0) { Write-Warn "$skipped file(s) skipped (already exist — use -Force to overwrite)" }
if ($errors  -gt 0) { Write-Err "$errors error(s)" }
Write-Host ""
Write-Host "Next steps:" -ForegroundColor White
Write-Host "  1. cd $Target" -ForegroundColor Gray
Write-Host "  2. git init && git add . && git commit -m 'chore: init AI orchestration framework'" -ForegroundColor Gray
Write-Host "  3. Configure Gemini Gem with .gemini\GEMINI.md instructions" -ForegroundColor Gray
Write-Host "  4. Start first task: bash scripts/ai/init_task.sh my-feature $Prefix" -ForegroundColor Gray
Write-Host ""
Write-Host "See README.md for full documentation." -ForegroundColor Cyan
