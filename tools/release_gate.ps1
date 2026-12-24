# ScrapTitan Release Gate (PowerShell 5.1 compatible)
$ErrorActionPreference = "Stop"

$RepoRoot = Split-Path -Parent $PSScriptRoot
Push-Location $RepoRoot

$ExitCode = 0
$Failures = New-Object System.Collections.Generic.List[string]

function Add-Failure {
    param([string]$Message)
    $script:ExitCode = 1
    $script:Failures.Add($Message)
    Write-Host "[FAIL] $Message" -ForegroundColor Red
}

try {
    # Prepend Rokit, Aftman, Cargo, and Git to PATH
    $env:Path = "$env:USERPROFILE\.rokit\bin;$env:USERPROFILE\.aftman\bin;$env:USERPROFILE\.cargo\bin;C:\Program Files\Git\cmd;$env:Path"

    # 1. Check LUAU_COUNT and MISSING_STRICT
    $LuauFiles = Get-ChildItem -Path "src" -Filter "*.luau" -Recurse -File
    $LuauCount = $LuauFiles.Count
    $MissingStrictFiles = New-Object System.Collections.Generic.List[string]

    foreach ($File in $LuauFiles) {
        $FirstLine = Get-Content -Path $File.FullName -TotalCount 1 -ErrorAction SilentlyContinue
        if ($null -eq $FirstLine -or $FirstLine.Trim() -ne "--!strict") {
            $MissingStrictFiles.Add($File.FullName)
        }
    }
    $MissingStrict = $MissingStrictFiles.Count
    if ($MissingStrict -ne 0) {
        Add-Failure "MISSING_STRICT=$MissingStrict (expected 0): $($MissingStrictFiles -join ', ')"
    }

    # 2. Check SCHEMA_VERSION == 6 in src/server/services/DataService.luau
    $DataServicePath = Join-Path $RepoRoot "src\server\services\DataService.luau"
    if (-not (Test-Path $DataServicePath)) {
        Add-Failure "Missing $DataServicePath"
    } else {
        $SchemaMatch = Select-String -Path $DataServicePath -Pattern 'local\s+SCHEMA_VERSION\s*=\s*6\b'
        if (-not $SchemaMatch) {
            Add-Failure "SCHEMA_VERSION is not 6 in src/server/services/DataService.luau"
        }
    }

    # 3. Check RBXASSETID_HITS == 0 outside AsphaltPbrAssets.luau and AsphaltAudioAssets.luau
    $AllowedAsphaltFiles = @(
        "AsphaltPbrAssets.luau",
        "AsphaltAudioAssets.luau"
    )
    $RbxAssetIdFiles = New-Object System.Collections.Generic.List[string]
    foreach ($File in $LuauFiles) {
        if ($AllowedAsphaltFiles -contains $File.Name) {
            continue
        }
        $Hits = Select-String -Path $File.FullName -Pattern 'rbxassetid://' -SimpleMatch
        if ($Hits) {
            $RbxAssetIdFiles.Add("$($File.Name) ($($Hits.Count))")
        }
    }
    $RbxAssetIdHits = $RbxAssetIdFiles.Count
    if ($RbxAssetIdHits -ne 0) {
        Add-Failure "RBXASSETID_HITS=$RbxAssetIdHits (expected 0 outside Asphalt whitelist): $($RbxAssetIdFiles -join ', ')"
    }

    # 4. Check FBX_COUNT and 1:1 parity with AssetRegistry.luau
    $FbxDir = Join-Path $RepoRoot "assets\blender\exports"
    $FbxBasenames = @()
    if (Test-Path $FbxDir) {
        $FbxBasenames = @(Get-ChildItem -Path $FbxDir -Filter "*.fbx" -File | ForEach-Object { $_.BaseName } | Sort-Object -Unique)
    }
    $FbxCount = $FbxBasenames.Count

    $RegistryPath = Join-Path $RepoRoot "src\shared\config\AssetRegistry.luau"
    if (-not (Test-Path $RegistryPath)) {
        Add-Failure "Missing $RegistryPath"
    } else {
        $RegistryContent = Get-Content -Path $RegistryPath -Raw
        $NamesBlockMatch = [regex]::Match($RegistryContent, 'AssetRegistry\.NAMES\s*=\s*table\.freeze\(\{(.*?)\}\)', [System.Text.RegularExpressions.RegexOptions]::Singleline)
        if (-not $NamesBlockMatch.Success) {
            Add-Failure "Could not parse AssetRegistry.NAMES in src/shared/config/AssetRegistry.luau"
        } else {
            $RegistryNames = @([regex]::Matches($NamesBlockMatch.Groups[1].Value, '=\s*"([^"]+)"') | ForEach-Object { $_.Groups[1].Value } | Sort-Object -Unique)
            $MissingInRegistry = @($FbxBasenames | Where-Object { $RegistryNames -notcontains $_ })
            $MissingFbx = @($RegistryNames | Where-Object { $FbxBasenames -notcontains $_ })

            if ($MissingInRegistry.Count -gt 0) {
                Add-Failure "FBX files missing from AssetRegistry.luau: $($MissingInRegistry -join ', ')"
            }
            if ($MissingFbx.Count -gt 0) {
                Add-Failure "AssetRegistry.luau entries missing FBX in assets/blender/exports: $($MissingFbx -join ', ')"
            }
        }
    }

    # 5. Check OBSIDIAN_MD_COUNT
    $ObsidianDir = Join-Path $RepoRoot "docs\Obsidian_roblox_vault"
    $ObsidianMdCount = 0
    if (Test-Path $ObsidianDir) {
        $ObsidianMdCount = (Get-ChildItem -Path $ObsidianDir -Filter "*.md" -Recurse -File).Count
    }

    # 6. Run selene src/
    $SeleneCmd = Get-Command selene -ErrorAction SilentlyContinue
    if (-not $SeleneCmd) {
        Add-Failure "selene not found in PATH"
    } else {
        Write-Host "[INFO] Running selene src/..."
        & selene src/
        if ($LASTEXITCODE -ne 0) {
            Add-Failure "selene src/ failed with exit code $LASTEXITCODE"
        }
    }

    # 7. Non-blocking luau-lsp diagnostics if luau-lsp and rojo are in PATH
    $LuauLspCmd = Get-Command luau-lsp -ErrorAction SilentlyContinue
    $RojoCmd = Get-Command rojo -ErrorAction SilentlyContinue
    if ($LuauLspCmd -and $RojoCmd) {
        Write-Host "[INFO] Running non-blocking luau-lsp diagnostics..."
        $SourcemapCreated = $false
        try {
            & rojo sourcemap default.project.json -o sourcemap.json
            if ($LASTEXITCODE -eq 0 -and (Test-Path "sourcemap.json")) {
                $SourcemapCreated = $true
                $LspArgs = @("analyze", "--sourcemap=sourcemap.json")
                if (Test-Path "globalTypes.d.luau") {
                    $LspArgs += "--definitions=globalTypes.d.luau"
                }
                $LspArgs += "src/"
                & luau-lsp @LspArgs
                if ($LASTEXITCODE -ne 0) {
                    Write-Host "[WARN] luau-lsp reported diagnostics (exit code $LASTEXITCODE, non-blocking)" -ForegroundColor Yellow
                }
            } else {
                Write-Host "[WARN] rojo sourcemap failed (non-blocking)" -ForegroundColor Yellow
            }
        } finally {
            if ($SourcemapCreated -and (Test-Path "sourcemap.json")) {
                Remove-Item -Path "sourcemap.json" -Force -ErrorAction SilentlyContinue
            }
        }
    }

    # 8. Run lune tests (tests/run_all.luau)
    $TestEntry = Join-Path $RepoRoot "tests\run_all.luau"
    if (-not (Test-Path $TestEntry)) {
        Add-Failure "Missing $TestEntry"
    } else {
        $LuneCmd = Get-Command lune -ErrorAction SilentlyContinue
        if (-not $LuneCmd) {
            Add-Failure "lune not found in PATH"
        } else {
            Write-Host "[INFO] Running lune run tests/run_all.luau..."
            & lune run tests/run_all.luau
            if ($LASTEXITCODE -ne 0) {
                Add-Failure "lune run tests/run_all.luau failed with exit code $LASTEXITCODE"
            }
        }
    }

    # 9. Vault-Pruefskript (nur Warnung, blockiert das Gate nie)
    $VaultCheck = Join-Path $RepoRoot "tools\vault\pruefen.luau"
    if ((Test-Path $VaultCheck) -and (Get-Command lune -ErrorAction SilentlyContinue)) {
        Write-Host "[INFO] Running lune run tools/vault/pruefen.luau (non-blocking)..."
        & lune run tools/vault/pruefen.luau
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[WARN] Vault-Pruefskript meldete Funde (non-blocking)" -ForegroundColor Yellow
        }
    }

    Write-Host ""
    Write-Host "LUAU_COUNT=$LuauCount MISSING_STRICT=$MissingStrict RBXASSETID_HITS=$RbxAssetIdHits FBX_COUNT=$FbxCount OBSIDIAN_MD_COUNT=$ObsidianMdCount"

    if ($ExitCode -ne 0) {
        Write-Host "[GATE FAILED] $($Failures.Count) issue(s) found." -ForegroundColor Red
    } else {
        Write-Host "[GATE PASSED] All checks succeeded." -ForegroundColor Green
    }
} finally {
    Pop-Location
}

exit $ExitCode
