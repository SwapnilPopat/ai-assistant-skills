param(
    [string]$SourceRoot = (Join-Path $PSScriptRoot "..\skills"),
    [Alias("TargetRoot")]
    [string[]]$TargetRoots = @(
        (Join-Path $HOME ".copilot\skills"),
        (Join-Path $HOME ".antigravity\skills"),
        (Join-Path $HOME ".claude\skills"),
        (Join-Path $HOME ".codex\skills")
    ),
    [switch]$ExistingOnly,
    [switch]$Clean
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $SourceRoot)) {
    throw "Source skills folder not found: $SourceRoot"
}

$resolvedSourceRoot = (Resolve-Path -Path $SourceRoot).Path

$effectiveTargets = @(
    $TargetRoots |
    Where-Object { -not [string]::IsNullOrWhiteSpace($_) } |
    ForEach-Object { $_.Trim() } |
    Select-Object -Unique
)

if ($effectiveTargets.Count -eq 0) {
    throw "At least one target root must be provided."
}

$targetsToSync = @()
if ($ExistingOnly) {
    foreach ($targetRoot in $effectiveTargets) {
        if (Test-Path -Path $targetRoot -PathType Container) {
            $targetsToSync += $targetRoot
        }
        else {
            Write-Host "Skipping missing target $targetRoot (ExistingOnly)"
        }
    }

    if ($targetsToSync.Count -eq 0) {
        Write-Host "No existing target folders found. Nothing to sync."
        exit 0
    }
}
else {
    $targetsToSync = $effectiveTargets
}

$sourceSkillFiles = Get-ChildItem -Path $SourceRoot -Recurse -File -Filter "SKILL.md"
if ($sourceSkillFiles.Count -eq 0) {
    Write-Host "No SKILL.md files found under $SourceRoot"
    exit 0
}

$allSkillDirectories = $sourceSkillFiles |
    ForEach-Object { $_.Directory } |
    Sort-Object -Property FullName -Unique

$skillDirectoryLookup = @{}
foreach ($skill in $allSkillDirectories) {
    $skillDirectoryLookup[$skill.FullName] = $true
}

$sourceSkills = $allSkillDirectories |
    Where-Object {
        $ancestor = $_.Parent
        while ($ancestor -and $ancestor.FullName -ne $resolvedSourceRoot) {
            if ($skillDirectoryLookup.ContainsKey($ancestor.FullName)) {
                return $false
            }

            $ancestor = $ancestor.Parent
        }

        return $true
    }

$duplicateSkillNames = $sourceSkills |
    Group-Object -Property Name |
    Where-Object { $_.Count -gt 1 }

if ($duplicateSkillNames.Count -gt 0) {
    $duplicates = $duplicateSkillNames | ForEach-Object { $_.Name } | Sort-Object
    throw "Duplicate skill folder names detected under ${SourceRoot}: $($duplicates -join ', '). Skill folder names must be unique because target folders are flat."
}

foreach ($targetRoot in $targetsToSync) {
    if (-not (Test-Path -Path $targetRoot -PathType Container)) {
        New-Item -ItemType Directory -Force -Path $targetRoot | Out-Null
    }

    $keep = @{}
    foreach ($skill in $sourceSkills) {
        $keep[$skill.Name] = $true
        $destination = Join-Path $targetRoot $skill.Name

        if (-not (Test-Path $destination)) {
            New-Item -ItemType Directory -Force -Path $destination | Out-Null
        }

        $mode = if ($Clean) { "/MIR" } else { "/E" }
        $robocopyArgs = @(
            $skill.FullName,
            $destination,
            $mode,
            "/R:2",
            "/W:1",
            "/NFL",
            "/NDL",
            "/NJH",
            "/NJS",
            "/NP"
        )

        robocopy @robocopyArgs | Out-Null
        if ($LASTEXITCODE -gt 7) {
            throw "Sync failed for skill '$($skill.Name)' to '$targetRoot' with robocopy exit code $LASTEXITCODE"
        }

        Write-Host "Synced $($skill.Name) -> $targetRoot"
    }

    if ($Clean) {
        Get-ChildItem -Path $targetRoot -Directory | ForEach-Object {
            if (-not $keep.ContainsKey($_.Name)) {
                Remove-Item -Recurse -Force $_.FullName
                Write-Host "Removed stale skill $($_.Name) from $targetRoot"
            }
        }
    }

    Write-Host "Done. Skills synced to $targetRoot"
}
