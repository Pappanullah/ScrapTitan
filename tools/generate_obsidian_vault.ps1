<#
.SYNOPSIS
    Generates the automated Obsidian Architecture Knowledge Graph for ScrapTitan.

.DESCRIPTION
    Zero-dependency PowerShell 5.1+ generator that parses the ScrapTitan Luau codebase,
    Blender FBX exports, and ASSET_IMPORT_MAP.md to build a fully cross-linked Obsidian
    Vault under docs/Obsidian_roblox_vault/ with pre-configured color-coded graph.json
    and automated WikiLink integrity verification.

.PARAMETER ProjectRoot
    Optional path to the ScrapTitan repository root. Defaults to the parent directory of this script.
#>
[CmdletBinding()]
param(
    [string]$ProjectRoot = ''
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

if ([string]::IsNullOrWhiteSpace($ProjectRoot)) {
    $scriptDir = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
    $ProjectRoot = Split-Path -Parent $scriptDir
}

$Utf8NoBom = New-Object System.Text.UTF8Encoding($false)

function Write-Utf8File {
    param(
        [Parameter(Mandatory = $true)][string]$Path,
        [Parameter(Mandatory = $true)][string]$Content
    )
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    $normalized = $Content -replace "`r`n", "`n"
    [System.IO.File]::WriteAllText($Path, $normalized, $Utf8NoBom)
}

function Convert-HexToObsidianRgb {
    param([Parameter(Mandatory = $true)][string]$Hex)
    $clean = $Hex.TrimStart('#')
    return [Convert]::ToInt32($clean, 16)
}

function Format-WikiLink {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][System.Collections.Generic.HashSet[string]]$ValidNotes
    )
    if ($ValidNotes.Contains($Name)) {
        return "[[$Name]]"
    }
    return "``$Name``"
}

function Parse-LuauModule {
    param(
        [Parameter(Mandatory = $true)][System.IO.FileInfo]$File,
        [Parameter(Mandatory = $true)][string]$Category,
        [Parameter(Mandatory = $true)][string]$RepoRoot
    )

    $raw = [System.IO.File]::ReadAllText($File.FullName)
    $lines = $raw -split "`r?`n"
    $moduleName = [System.IO.Path]::GetFileNameWithoutExtension($File.Name)
    $relPath = $File.FullName.Substring($RepoRoot.Length).TrimStart('\', '/') -replace '\\', '/'

    $requires = New-Object System.Collections.Generic.HashSet[string]
    $firedRemotes = @{}      # remoteName -> HashSet of call types (FireClient, FireAllClients, FireServer)
    $handledRemotes = @{}    # remoteName -> HashSet of event types (OnServerEvent, OnClientEvent)
    $localRemoteVars = @{}   # varName -> remoteName
    $securityMethods = New-Object System.Collections.Generic.HashSet[string]
    $publicFunctions = New-Object System.Collections.Generic.List[string]
    $hasPlayerRemoving = $false
    $usesSecurityAudit = $false

    foreach ($line in $lines) {
        # Skip pure comment lines
        if ($line -match '^\s*--') {
            continue
        }

        # 1. Extract require(...) -> last WaitForChild("Name")
        if ($line -match 'require\((.+)\)') {
            $reqExpr = $Matches[1]
            $wfcMatches = [regex]::Matches($reqExpr, 'WaitForChild\("([^"]+)"\)')
            if ($wfcMatches.Count -gt 0) {
                $depName = $wfcMatches[$wfcMatches.Count - 1].Groups[1].Value
                if ($depName -ne $moduleName) {
                    [void]$requires.Add($depName)
                }
            }
        }

        # 2. Track local variable bound to Remotes.get("RemoteName")
        if ($line -match 'local\s+(\w+)\s*=\s*Remotes\.get\("([^"]+)"\)') {
            $localRemoteVars[$Matches[1]] = $Matches[2]
        }

        # 3. Direct Remotes.get("RemoteName") usages
        $directMatches = [regex]::Matches($line, 'Remotes\.get\("([^"]+)"\)\s*[:\.]\s*(FireClient|FireAllClients|FireServer|OnServerEvent|OnClientEvent)')
        foreach ($m in $directMatches) {
            $rName = $m.Groups[1].Value
            $op = $m.Groups[2].Value
            if ($op -like 'Fire*') {
                if (-not $firedRemotes.ContainsKey($rName)) {
                    $firedRemotes[$rName] = New-Object System.Collections.Generic.HashSet[string]
                }
                [void]$firedRemotes[$rName].Add($op)
            } else {
                if (-not $handledRemotes.ContainsKey($rName)) {
                    $handledRemotes[$rName] = New-Object System.Collections.Generic.HashSet[string]
                }
                [void]$handledRemotes[$rName].Add($op)
            }
        }

        # 4. Indirect variable-bound remote usages
        if ($localRemoteVars.Count -gt 0) {
            foreach ($varName in $localRemoteVars.Keys) {
                $pattern = "\b$([regex]::Escape($varName))\s*[:\.]\s*(FireClient|FireAllClients|FireServer|OnServerEvent|OnClientEvent)"
                $varMatches = [regex]::Matches($line, $pattern)
                foreach ($m in $varMatches) {
                    $rName = $localRemoteVars[$varName]
                    $op = $m.Groups[1].Value
                    if ($op -like 'Fire*') {
                        if (-not $firedRemotes.ContainsKey($rName)) {
                            $firedRemotes[$rName] = New-Object System.Collections.Generic.HashSet[string]
                        }
                        [void]$firedRemotes[$rName].Add($op)
                    } else {
                        if (-not $handledRemotes.ContainsKey($rName)) {
                            $handledRemotes[$rName] = New-Object System.Collections.Generic.HashSet[string]
                        }
                        [void]$handledRemotes[$rName].Add($op)
                    }
                }
            }
        }

        # 5. SecurityAudit usage
        if ($line -match 'SecurityAudit') {
            $usesSecurityAudit = $true
            $secMatches = [regex]::Matches($line, 'SecurityAudit\.(\w+)')
            foreach ($sm in $secMatches) {
                [void]$securityMethods.Add($sm.Groups[1].Value)
            }
        }

        # 6. PlayerRemoving cleanup hook
        if ($line -match 'PlayerRemoving') {
            $hasPlayerRemoving = $true
        }

        # 7. Public module functions: function ModuleName.funcName(...)
        if ($line -match "^\s*function\s+$([regex]::Escape($moduleName))\.(\w+)\s*\(") {
            $fn = $Matches[1]
            if (-not $publicFunctions.Contains($fn)) {
                [void]$publicFunctions.Add($fn)
            }
        }
    }

    return [PSCustomObject]@{
        Name              = $moduleName
        Category          = $Category
        RelPath           = $relPath
        Loc               = $lines.Count
        Requires          = @($requires | Sort-Object)
        FiredRemotes      = $firedRemotes
        HandledRemotes    = $handledRemotes
        UsesSecurityAudit = $usesSecurityAudit
        SecurityMethods   = @($securityMethods | Sort-Object)
        HasPlayerRemoving = $hasPlayerRemoving
        PublicFunctions   = @($publicFunctions)
    }
}

# ---------------------------------------------------------------------------
# 1. Resolve paths & scan real codebase
# ---------------------------------------------------------------------------
$ProjectRoot = (Resolve-Path -LiteralPath $ProjectRoot).Path
$VaultRoot = Join-Path $ProjectRoot 'docs\Obsidian_roblox_vault'
$SrcRoot = Join-Path $ProjectRoot 'src'

$ServicesDir    = Join-Path $SrcRoot 'server\services'
$ControllersDir = Join-Path $SrcRoot 'client\controllers'
$UiDir          = Join-Path $SrcRoot 'client\ui'
$ConfigDir      = Join-Path $SrcRoot 'shared\config'
$RemotesFile    = Join-Path $SrcRoot 'shared\network\Remotes.luau'
$ServerInitFile = Join-Path $SrcRoot 'server\init.server.luau'
$ClientInitFile = Join-Path $SrcRoot 'client\init.client.luau'
$ExportsDir     = Join-Path $ProjectRoot 'assets\blender\exports'
$AssetMapFile   = Join-Path $ProjectRoot 'docs\ASSET_IMPORT_MAP.md'

$allLuauFiles = @(Get-ChildItem -Path $SrcRoot -Recurse -Filter '*.luau')
$totalLuauCount = $allLuauFiles.Count

$serviceFiles    = @(Get-ChildItem -Path $ServicesDir -Filter '*.luau' | Sort-Object Name)
$controllerFiles = @(Get-ChildItem -Path $ControllersDir -Filter '*.luau' | Sort-Object Name)
$uiFiles         = @(Get-ChildItem -Path $UiDir -Filter '*.luau' | Sort-Object Name)
$configFiles     = @(Get-ChildItem -Path $ConfigDir -Filter '*.luau' | Sort-Object Name)
$fbxFiles        = if (Test-Path -LiteralPath $ExportsDir) { @(Get-ChildItem -Path $ExportsDir -Filter '*.fbx' | Sort-Object Name) } else { @() }

# Parse all modules
$services    = @($serviceFiles    | ForEach-Object { Parse-LuauModule -File $_ -Category 'service'    -RepoRoot $ProjectRoot })
$controllers = @($controllerFiles | ForEach-Object { Parse-LuauModule -File $_ -Category 'controller' -RepoRoot $ProjectRoot })
$uiModules   = @($uiFiles         | ForEach-Object { Parse-LuauModule -File $_ -Category 'ui'         -RepoRoot $ProjectRoot })
$configs     = @($configFiles     | ForEach-Object { Parse-LuauModule -File $_ -Category 'config'     -RepoRoot $ProjectRoot })

$serverInit = Parse-LuauModule -File (Get-Item -LiteralPath $ServerInitFile) -Category 'server_init' -RepoRoot $ProjectRoot
$clientInit = Parse-LuauModule -File (Get-Item -LiteralPath $ClientInitFile) -Category 'client_init' -RepoRoot $ProjectRoot

$allModules = @()
$allModules += $services
$allModules += $controllers
$allModules += $uiModules
$allModules += $configs

# Parse Remotes.luau for REMOTE_NAMES
$remotesRaw = [System.IO.File]::ReadAllText($RemotesFile)
$remoteNames = New-Object System.Collections.Generic.List[string]
if ($remotesRaw -match '(?s)local\s+REMOTE_NAMES\s*:\s*\{\s*string\s*\}\s*=\s*\{(.*?)\}') {
    $block = $Matches[1]
    $rmMatches = [regex]::Matches($block, '"([^"]+)"')
    foreach ($rm in $rmMatches) {
        $rVal = $rm.Groups[1].Value
        if (-not $remoteNames.Contains($rVal)) {
            [void]$remoteNames.Add($rVal)
        }
    }
}
$sortedRemotes = @($remoteNames | Sort-Object)

# Parse docs/ASSET_IMPORT_MAP.md
$assetRows = New-Object System.Collections.Generic.List[PSCustomObject]
$assetMapLookup = @{}
if (Test-Path -LiteralPath $AssetMapFile) {
    $mapLines = [System.IO.File]::ReadAllLines($AssetMapFile)
    foreach ($ml in $mapLines) {
        if ($ml -match '^\|\s*`([^`]+\.fbx)`\s*\|\s*`([^`]+)`\s*\|\s*([^|]+)\|\s*([^|]+)\|\s*([^|]+)\|') {
            $fbxName   = $Matches[1].Trim()
            $assetName = $Matches[2].Trim()
            $usedByRaw = $Matches[3].Trim()
            $fallback  = $Matches[4].Trim()
            $statusRaw = $Matches[5].Trim()
            $isImported = ($statusRaw -match 'Importiert')
            $obj = [PSCustomObject]@{
                FbxFile    = $fbxName
                AssetName  = $assetName
                UsedByRaw  = $usedByRaw
                Fallback   = $fallback
                Status     = $statusRaw
                IsImported = $isImported
            }
            [void]$assetRows.Add($obj)
            $assetMapLookup[$fbxName] = $obj
        }
    }
}
# Include any .fbx on disk not listed in ASSET_IMPORT_MAP.md
foreach ($fbx in $fbxFiles) {
    if (-not $assetMapLookup.ContainsKey($fbx.Name)) {
        $base = [System.IO.Path]::GetFileNameWithoutExtension($fbx.Name)
        $obj = [PSCustomObject]@{
            FbxFile    = $fbx.Name
            AssetName  = $base
            UsedByRaw  = 'Unmapped'
            Fallback   = 'Procedural'
            Status     = 'Pending Import'
            IsImported = $false
        }
        [void]$assetRows.Add($obj)
        $assetMapLookup[$fbx.Name] = $obj
    }
}
$importedAssetCount = @($assetRows | Where-Object { $_.IsImported }).Count
$pendingAssetCount  = $assetRows.Count - $importedAssetCount

# ---------------------------------------------------------------------------
# 2. Build reverse dependency maps & remote sender/listener maps
# ---------------------------------------------------------------------------
$referencedBy = @{}
foreach ($m in $allModules) {
    $referencedBy[$m.Name] = New-Object System.Collections.Generic.HashSet[string]
}
foreach ($m in $allModules) {
    foreach ($dep in $m.Requires) {
        if ($referencedBy.ContainsKey($dep)) {
            [void]$referencedBy[$dep].Add($m.Name)
        }
    }
}

$remoteSenders   = @{}
$remoteListeners = @{}
foreach ($r in $sortedRemotes) {
    $remoteSenders[$r]   = New-Object System.Collections.Generic.List[PSCustomObject]
    $remoteListeners[$r] = New-Object System.Collections.Generic.List[PSCustomObject]
}

foreach ($m in $allModules) {
    foreach ($r in $m.FiredRemotes.Keys) {
        if (-not $remoteSenders.ContainsKey($r)) {
            $remoteSenders[$r] = New-Object System.Collections.Generic.List[PSCustomObject]
        }
        $ops = (@($m.FiredRemotes[$r] | Sort-Object) -join ', ')
        [void]$remoteSenders[$r].Add([PSCustomObject]@{
            Module   = $m.Name
            Category = $m.Category
            Ops      = $ops
        })
    }
    foreach ($r in $m.HandledRemotes.Keys) {
        if (-not $remoteListeners.ContainsKey($r)) {
            $remoteListeners[$r] = New-Object System.Collections.Generic.List[PSCustomObject]
        }
        $ops = (@($m.HandledRemotes[$r] | Sort-Object) -join ', ')
        [void]$remoteListeners[$r].Add([PSCustomObject]@{
            Module   = $m.Name
            Category = $m.Category
            Ops      = $ops
        })
    }
}

# Build authoritative set of all generated note basenames (guarantees 0 broken WikiLinks)
$validNotes = New-Object System.Collections.Generic.HashSet[string]
[void]$validNotes.Add('00_Dashboard')
[void]$validNotes.Add('06_Overhaul_Log')
[void]$validNotes.Add('Blender_Assets_Overview')
[void]$validNotes.Add('Figma_Design_System')
foreach ($m in $allModules) { [void]$validNotes.Add($m.Name) }
foreach ($r in $sortedRemotes) { [void]$validNotes.Add($r) }

# ---------------------------------------------------------------------------
# 3. Prepare Vault directory structure (preserve .obsidian user settings)
# ---------------------------------------------------------------------------
$vaultSubDirs = @(
    '01_Services',
    '02_Controllers_UI',
    '03_Remotes',
    '04_Config_Balancing',
    '05_Assets_Design'
)

foreach ($sub in $vaultSubDirs) {
    $subPath = Join-Path $VaultRoot $sub
    if (Test-Path -LiteralPath $subPath) {
        Get-ChildItem -Path $subPath -Filter '*.md' | Remove-Item -Force
    } else {
        New-Item -ItemType Directory -Path $subPath -Force | Out-Null
    }
}

# Clean up starter template files if present
$starterWelcome = Join-Path $VaultRoot 'Willkommen.md'
if (Test-Path -LiteralPath $starterWelcome) {
    Remove-Item -LiteralPath $starterWelcome -Force
}
$starterUntitled = Join-Path $VaultRoot 'Unbenannt'
if (Test-Path -LiteralPath $starterUntitled) {
    $items = @(Get-ChildItem -LiteralPath $starterUntitled -Force)
    if ($items.Count -eq 0) {
        Remove-Item -LiteralPath $starterUntitled -Force
    }
}

# ---------------------------------------------------------------------------
# 4. Generate 01_Services/<ServiceName>.md
# ---------------------------------------------------------------------------
foreach ($svc in $services) {
    $sb = New-Object System.Text.StringBuilder
    $secBool = if ($svc.UsesSecurityAudit) { 'true' } else { 'false' }
    $remBool = if ($svc.HasPlayerRemoving) { 'true' } else { 'false' }

    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('tags: [service, server]')
    [void]$sb.AppendLine('layer: server')
    [void]$sb.AppendLine('status: active')
    [void]$sb.AppendLine("source: $($svc.RelPath)")
    [void]$sb.AppendLine("loc: $($svc.Loc)")
    [void]$sb.AppendLine("security_audit: $secBool")
    [void]$sb.AppendLine("player_removing_cleanup: $remBool")
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("# $($svc.Name)")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("> **Layer:** Server Service | **Source:** ``$($svc.RelPath)`` | **LOC:** $($svc.Loc) | **Dashboard:** [[00_Dashboard]]")
    [void]$sb.AppendLine('')

    # Security & Lifecycle
    [void]$sb.AppendLine('## Security & Lifecycle')
    [void]$sb.AppendLine('')
    if ($svc.UsesSecurityAudit) {
        $methodsText = if ($svc.SecurityMethods.Count -gt 0) {
            ($svc.SecurityMethods | ForEach-Object { "``$_``" }) -join ', '
        } else {
            'Referenced'
        }
        [void]$sb.AppendLine("- **SecurityAudit:** Active ($methodsText)")
    } else {
        [void]$sb.AppendLine('- **SecurityAudit:** Not directly referenced')
    }
    $cleanupLabel = if ($svc.HasPlayerRemoving) { 'Yes (`Players.PlayerRemoving` connected)' } else { 'No direct `PlayerRemoving` hook' }
    [void]$sb.AppendLine("- **PlayerRemoving Cleanup:** $cleanupLabel")
    [void]$sb.AppendLine('')

    # Dependencies
    [void]$sb.AppendLine('## Dependencies (`require`)')
    [void]$sb.AppendLine('')
    if ($svc.Requires.Count -gt 0) {
        foreach ($dep in $svc.Requires) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $dep -ValidNotes $validNotes)")
        }
    } else {
        [void]$sb.AppendLine('- *None*')
    }
    [void]$sb.AppendLine('')

    # Referenced By
    $callers = @($referencedBy[$svc.Name] | Sort-Object)
    [void]$sb.AppendLine('## Referenced By')
    [void]$sb.AppendLine('')
    if ($callers.Count -gt 0) {
        foreach ($c in $callers) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $c -ValidNotes $validNotes)")
        }
    } else {
        [void]$sb.AppendLine('- *Bootstrapped via `src/server/init.server.luau`*')
    }
    [void]$sb.AppendLine('')

    # Remotes Fired
    [void]$sb.AppendLine('## Remotes Fired')
    [void]$sb.AppendLine('')
    $firedKeys = @($svc.FiredRemotes.Keys | Sort-Object)
    if ($firedKeys.Count -gt 0) {
        foreach ($r in $firedKeys) {
            $ops = (@($svc.FiredRemotes[$r] | Sort-Object) -join ', ')
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $r -ValidNotes $validNotes) (``$ops``)")
        }
    } else {
        [void]$sb.AppendLine('- *None*')
    }
    [void]$sb.AppendLine('')

    # Remotes Handled
    [void]$sb.AppendLine('## Remotes Handled')
    [void]$sb.AppendLine('')
    $handledKeys = @($svc.HandledRemotes.Keys | Sort-Object)
    if ($handledKeys.Count -gt 0) {
        foreach ($r in $handledKeys) {
            $ops = (@($svc.HandledRemotes[$r] | Sort-Object) -join ', ')
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $r -ValidNotes $validNotes) (``$ops``)")
        }
    } else {
        [void]$sb.AppendLine('- *None*')
    }
    [void]$sb.AppendLine('')

    # Public API
    if ($svc.PublicFunctions.Count -gt 0) {
        [void]$sb.AppendLine('## Public API')
        [void]$sb.AppendLine('')
        foreach ($fn in $svc.PublicFunctions) {
            [void]$sb.AppendLine("- ``$($svc.Name).$fn()``")
        }
        [void]$sb.AppendLine('')
    }

    $outPath = Join-Path $VaultRoot "01_Services\$($svc.Name).md"
    Write-Utf8File -Path $outPath -Content $sb.ToString()
}

# ---------------------------------------------------------------------------
# 5. Generate 02_Controllers_UI/<ModuleName>.md
# ---------------------------------------------------------------------------
$clientModules = @()
$clientModules += $controllers
$clientModules += $uiModules

foreach ($cm in $clientModules) {
    $roleTag = if ($cm.Category -eq 'controller') { 'controller' } else { 'ui' }
    $roleLabel = if ($cm.Category -eq 'controller') { 'Client Controller' } else { 'Client UI Module' }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine("tags: [client, $roleTag]")
    [void]$sb.AppendLine('layer: client')
    [void]$sb.AppendLine('status: active')
    [void]$sb.AppendLine("source: $($cm.RelPath)")
    [void]$sb.AppendLine("loc: $($cm.Loc)")
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("# $($cm.Name)")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("> **Layer:** $roleLabel | **Source:** ``$($cm.RelPath)`` | **LOC:** $($cm.Loc) | **Dashboard:** [[00_Dashboard]]")
    [void]$sb.AppendLine('')

    # Dependencies
    [void]$sb.AppendLine('## Dependencies (`require`)')
    [void]$sb.AppendLine('')
    if ($cm.Requires.Count -gt 0) {
        foreach ($dep in $cm.Requires) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $dep -ValidNotes $validNotes)")
        }
    } else {
        [void]$sb.AppendLine('- *None*')
    }
    [void]$sb.AppendLine('')

    # Referenced By
    $callers = @($referencedBy[$cm.Name] | Sort-Object)
    [void]$sb.AppendLine('## Referenced By')
    [void]$sb.AppendLine('')
    if ($callers.Count -gt 0) {
        foreach ($c in $callers) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $c -ValidNotes $validNotes)")
        }
    } else {
        [void]$sb.AppendLine('- *Bootstrapped via `src/client/init.client.luau`*')
    }
    [void]$sb.AppendLine('')

    # Remotes Fired
    [void]$sb.AppendLine('## Remotes Fired (`FireServer`)')
    [void]$sb.AppendLine('')
    $firedKeys = @($cm.FiredRemotes.Keys | Sort-Object)
    if ($firedKeys.Count -gt 0) {
        foreach ($r in $firedKeys) {
            $ops = (@($cm.FiredRemotes[$r] | Sort-Object) -join ', ')
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $r -ValidNotes $validNotes) (``$ops``)")
        }
    } else {
        [void]$sb.AppendLine('- *None*')
    }
    [void]$sb.AppendLine('')

    # Remotes Listened
    [void]$sb.AppendLine('## Remotes Listened (`OnClientEvent`)')
    [void]$sb.AppendLine('')
    $handledKeys = @($cm.HandledRemotes.Keys | Sort-Object)
    if ($handledKeys.Count -gt 0) {
        foreach ($r in $handledKeys) {
            $ops = (@($cm.HandledRemotes[$r] | Sort-Object) -join ', ')
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $r -ValidNotes $validNotes) (``$ops``)")
        }
    } else {
        [void]$sb.AppendLine('- *None*')
    }
    [void]$sb.AppendLine('')

    # Public API
    if ($cm.PublicFunctions.Count -gt 0) {
        [void]$sb.AppendLine('## Public API')
        [void]$sb.AppendLine('')
        foreach ($fn in $cm.PublicFunctions) {
            [void]$sb.AppendLine("- ``$($cm.Name).$fn()``")
        }
        [void]$sb.AppendLine('')
    }

    $outPath = Join-Path $VaultRoot "02_Controllers_UI\$($cm.Name).md"
    Write-Utf8File -Path $outPath -Content $sb.ToString()
}

# ---------------------------------------------------------------------------
# 6. Generate 03_Remotes/<RemoteName>.md
# ---------------------------------------------------------------------------
foreach ($rName in $sortedRemotes) {
    $senders = @($remoteSenders[$rName] | Sort-Object Module)
    $listeners = @($remoteListeners[$rName] | Sort-Object Module)

    $hasClientSend = (@($senders | Where-Object { $_.Ops -match 'FireServer' }).Count -gt 0)
    $hasServerSend = (@($senders | Where-Object { $_.Ops -match 'FireClient|FireAllClients' }).Count -gt 0)
    $hasServerRecv = (@($listeners | Where-Object { $_.Ops -match 'OnServerEvent' }).Count -gt 0)
    $hasClientRecv = (@($listeners | Where-Object { $_.Ops -match 'OnClientEvent' }).Count -gt 0)

    $direction = if (($hasClientSend -or $hasServerRecv) -and ($hasServerSend -or $hasClientRecv)) {
        'Bidirectional'
    } elseif ($hasClientSend -or $hasServerRecv) {
        'Client -> Server'
    } elseif ($hasServerSend -or $hasClientRecv) {
        'Server -> Client'
    } else {
        'Declared'
    }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('tags: [remote, network]')
    [void]$sb.AppendLine('layer: network')
    [void]$sb.AppendLine("direction: `"$direction`"")
    [void]$sb.AppendLine('status: active')
    [void]$sb.AppendLine('source: src/shared/network/Remotes.luau')
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("# $rName")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("> **Layer:** Network RemoteEvent | **Direction:** ``$direction`` | **Declared in:** ``src/shared/network/Remotes.luau`` | **Dashboard:** [[00_Dashboard]]")
    [void]$sb.AppendLine('')

    [void]$sb.AppendLine('## Senders')
    [void]$sb.AppendLine('')
    if ($senders.Count -gt 0) {
        foreach ($s in $senders) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $s.Module -ValidNotes $validNotes) (``$($s.Ops)``)")
        }
    } else {
        [void]$sb.AppendLine('- *No active sender detected*')
    }
    [void]$sb.AppendLine('')

    [void]$sb.AppendLine('## Listeners')
    [void]$sb.AppendLine('')
    if ($listeners.Count -gt 0) {
        foreach ($l in $listeners) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $l.Module -ValidNotes $validNotes) (``$($l.Ops)``)")
        }
    } else {
        [void]$sb.AppendLine('- *No active listener detected*')
    }
    [void]$sb.AppendLine('')

    $outPath = Join-Path $VaultRoot "03_Remotes\$rName.md"
    Write-Utf8File -Path $outPath -Content $sb.ToString()
}

# ---------------------------------------------------------------------------
# 7. Generate 04_Config_Balancing/<ConfigName>.md
# ---------------------------------------------------------------------------
foreach ($cfg in $configs) {
    $consumers = @($referencedBy[$cfg.Name] | Sort-Object)
    $serverConsumers = New-Object System.Collections.Generic.List[string]
    $clientConsumers = New-Object System.Collections.Generic.List[string]
    $sharedConsumers = New-Object System.Collections.Generic.List[string]

    foreach ($c in $consumers) {
        $matchMod = $allModules | Where-Object { $_.Name -eq $c } | Select-Object -First 1
        if ($matchMod) {
            if ($matchMod.Category -eq 'service') { [void]$serverConsumers.Add($c) }
            elseif ($matchMod.Category -eq 'config') { [void]$sharedConsumers.Add($c) }
            else { [void]$clientConsumers.Add($c) }
        }
    }
    # Check init.server / init.client bootstrap references
    $usedByServerInit = ($serverInit.Requires -contains $cfg.Name)
    $usedByClientInit = ($clientInit.Requires -contains $cfg.Name)

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('tags: [config, balancing]')
    [void]$sb.AppendLine('layer: shared')
    [void]$sb.AppendLine('status: active')
    [void]$sb.AppendLine("source: $($cfg.RelPath)")
    [void]$sb.AppendLine("loc: $($cfg.Loc)")
    [void]$sb.AppendLine('---')
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("# $($cfg.Name)")
    [void]$sb.AppendLine('')
    [void]$sb.AppendLine("> **Layer:** Shared Config / Balancing | **Source:** ``$($cfg.RelPath)`` | **LOC:** $($cfg.Loc) | **Dashboard:** [[00_Dashboard]]")
    [void]$sb.AppendLine('')

    [void]$sb.AppendLine('## Dependencies (`require`)')
    [void]$sb.AppendLine('')
    if ($cfg.Requires.Count -gt 0) {
        foreach ($dep in $cfg.Requires) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $dep -ValidNotes $validNotes)")
        }
    } else {
        [void]$sb.AppendLine('- *Standalone configuration module*')
    }
    [void]$sb.AppendLine('')

    [void]$sb.AppendLine('## Server Consumers')
    [void]$sb.AppendLine('')
    if ($serverConsumers.Count -gt 0 -or $usedByServerInit) {
        foreach ($sc in $serverConsumers) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $sc -ValidNotes $validNotes)")
        }
        if ($usedByServerInit) {
            [void]$sb.AppendLine('- `src/server/init.server.luau`')
        }
    } else {
        [void]$sb.AppendLine('- *None*')
    }
    [void]$sb.AppendLine('')

    [void]$sb.AppendLine('## Client Consumers')
    [void]$sb.AppendLine('')
    if ($clientConsumers.Count -gt 0 -or $usedByClientInit) {
        foreach ($cc in $clientConsumers) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $cc -ValidNotes $validNotes)")
        }
        if ($usedByClientInit) {
            [void]$sb.AppendLine('- `src/client/init.client.luau`')
        }
    } else {
        [void]$sb.AppendLine('- *None*')
    }
    [void]$sb.AppendLine('')

    if ($sharedConsumers.Count -gt 0) {
        [void]$sb.AppendLine('## Shared Consumers')
        [void]$sb.AppendLine('')
        foreach ($shc in $sharedConsumers) {
            [void]$sb.AppendLine("- $(Format-WikiLink -Name $shc -ValidNotes $validNotes)")
        }
        [void]$sb.AppendLine('')
    }

    $outPath = Join-Path $VaultRoot "04_Config_Balancing\$($cfg.Name).md"
    Write-Utf8File -Path $outPath -Content $sb.ToString()
}

# ---------------------------------------------------------------------------
# 8. Generate 05_Assets_Design/Blender_Assets_Overview.md
# ---------------------------------------------------------------------------
$sbBlender = New-Object System.Text.StringBuilder
[void]$sbBlender.AppendLine('---')
[void]$sbBlender.AppendLine('tags: [asset, blender, design]')
[void]$sbBlender.AppendLine('layer: assets')
[void]$sbBlender.AppendLine('status: active')
[void]$sbBlender.AppendLine("fbx_count: $($fbxFiles.Count)")
[void]$sbBlender.AppendLine("imported_count: $importedAssetCount")
[void]$sbBlender.AppendLine("pending_count: $pendingAssetCount")
[void]$sbBlender.AppendLine('---')
[void]$sbBlender.AppendLine('')
[void]$sbBlender.AppendLine('# Blender Assets Overview')
[void]$sbBlender.AppendLine('')
[void]$sbBlender.AppendLine("> **Exports Directory:** ``assets/blender/exports/`` | **Runtime Swapper:** [[AssetRegistry]] | **Dashboard:** [[00_Dashboard]]")
[void]$sbBlender.AppendLine('')
[void]$sbBlender.AppendLine("## Pipeline Status")
[void]$sbBlender.AppendLine('')
[void]$sbBlender.AppendLine("| Metric | Count |")
[void]$sbBlender.AppendLine("| :--- | ---: |")
[void]$sbBlender.AppendLine("| Total ``.fbx`` Files on Disk | **$($fbxFiles.Count)** |")
[void]$sbBlender.AppendLine("| Mapped in ``docs/ASSET_IMPORT_MAP.md`` | **$($assetRows.Count)** |")
[void]$sbBlender.AppendLine("| Imported into Roblox Studio | **$importedAssetCount** |")
[void]$sbBlender.AppendLine("| Pending Batch Import | **$pendingAssetCount** |")
[void]$sbBlender.AppendLine('')
[void]$sbBlender.AppendLine('## Asset Import Table')
[void]$sbBlender.AppendLine('')
[void]$sbBlender.AppendLine('| FBX File | ReplicatedStorage Name | Used By | Procedural Fallback | Studio Status |')
[void]$sbBlender.AppendLine('| :--- | :--- | :--- | :--- | :--- |')

foreach ($row in $assetRows) {
    # Convert backticked Service names in UsedByRaw into clickable WikiLinks when they match a generated note
    $usedByLinked = [regex]::Replace($row.UsedByRaw, '`([A-Za-z0-9_]+)`', {
        param($m)
        $cand = $m.Groups[1].Value
        return (Format-WikiLink -Name $cand -ValidNotes $validNotes)
    })
    [void]$sbBlender.AppendLine("| ``$($row.FbxFile)`` | ``$($row.AssetName)`` | $usedByLinked | $($row.Fallback) | $($row.Status) |")
}
[void]$sbBlender.AppendLine('')
[void]$sbBlender.AppendLine('## Related Systems')
[void]$sbBlender.AppendLine('')
[void]$sbBlender.AppendLine('- [[AssetRegistry]] — Runtime model swapper with seamless procedural fallback')
[void]$sbBlender.AppendLine('- [[TitanSpawnerService]] — Titan heads, armor, cannons, cores, and scrap drops')
[void]$sbBlender.AppendLine('- [[WorldBuilderService]] — Industrial Bazaar hub stations, holo projectors, and canyon props')
[void]$sbBlender.AppendLine('- [[ToolVisualService]] — Tier 1–5 plasma cutter meshes')
[void]$sbBlender.AppendLine('- [[DockService]] & [[DockDefenseService]] — Player dock structures and laser turrets')
[void]$sbBlender.AppendLine('- [[Figma_Design_System]] — UI/UX counterpart')
[void]$sbBlender.AppendLine('')

Write-Utf8File -Path (Join-Path $VaultRoot '05_Assets_Design\Blender_Assets_Overview.md') -Content $sbBlender.ToString()

# ---------------------------------------------------------------------------
# 9. Generate 05_Assets_Design/Figma_Design_System.md
# ---------------------------------------------------------------------------
$sbFigma = New-Object System.Text.StringBuilder
[void]$sbFigma.AppendLine('---')
[void]$sbFigma.AppendLine('tags: [asset, figma, design]')
[void]$sbFigma.AppendLine('layer: design')
[void]$sbFigma.AppendLine('status: active')
[void]$sbFigma.AppendLine('figma_file: JuubDfACDqANXvU8ZThQgF')
[void]$sbFigma.AppendLine('---')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('# Figma Design System')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('> **Figma File Key:** `JuubDfACDqANXvU8ZThQgF` | **Code Theme:** [[UiTheme]] | **Dashboard:** [[00_Dashboard]]')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Design Tokens (`UiTheme.COLORS`)')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('| Token | RGB | Role |')
[void]$sbFigma.AppendLine('| :--- | :--- | :--- |')
[void]$sbFigma.AppendLine('| `BG_VOID` | `rgb(10, 12, 17)` | Deepest recessed slot & progress-bar track |')
[void]$sbFigma.AppendLine('| `BG_DARK` | `rgb(16, 19, 25)` | Deep industrial obsidian backdrop |')
[void]$sbFigma.AppendLine('| `BG_PANEL` | `rgb(24, 29, 38)` | Primary modal and HUD panel surface |')
[void]$sbFigma.AppendLine('| `BG_ELEVATED` | `rgb(30, 36, 48)` | Elevated slot, hover & active container surface |')
[void]$sbFigma.AppendLine('| `BG_CARD` | `rgb(34, 40, 52)` | Interactive item cards & stat tiles |')
[void]$sbFigma.AppendLine('| `BG_GLASS` | `rgb(18, 22, 30)` | Translucent HUD glass cards, tab bars & nav tiles |')
[void]$sbFigma.AppendLine('| `OCHRE` / `ACCENT_AMBER` | `rgb(235, 170, 58)` | Industrial amber/gold accent (Cash, Forge, Cut CTA) |')
[void]$sbFigma.AppendLine('| `ACCENT_GOLD` | `rgb(255, 206, 78)` | Highlighted rewards, SP badges & tier milestones |')
[void]$sbFigma.AppendLine('| `CYAN` / `ACCENT_CYAN` | `rgb(0, 228, 255)` | Plasma cutter, telemetry, holograms & active states |')
[void]$sbFigma.AppendLine('| `RED` / `ACCENT_DANGER` | `rgb(245, 68, 78)` | Core alarm, overload danger, close & sabotage |')
[void]$sbFigma.AppendLine('| `GREEN` / `ACCENT_SUCCESS` | `rgb(85, 235, 130)` | Ready states, shields, cash income & completed claims |')
[void]$sbFigma.AppendLine('| `PURPLE` / `ACCENT_MAGENTA` | `rgb(195, 75, 255)` | Mythic/Abyssal cores, crates, relics & mutators |')
[void]$sbFigma.AppendLine('| `TEXT_MAIN` | `rgb(242, 245, 250)` | High-contrast primary typography |')
[void]$sbFigma.AppendLine('| `TEXT_DIM` | `rgb(168, 178, 195)` | Secondary labels & metadata |')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 34 — Industrial Cyber-Salvage Component Spec')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Radii (`UiTheme.RADII`):** `SM = 6px`, `MD = 10px`, `LG = 14px`, `PILL = 100%`')
[void]$sbFigma.AppendLine('- **Strokes (`UiTheme.STROKES`):** `HAIRLINE = 1px`, `PANEL = 1.5px`, `ACCENT = 2px`')
[void]$sbFigma.AppendLine('- **Master Factories in [[UiTheme]]:** `createNavTile` (`88x42` 2x4 grid tile with top accent bar, glyph, label, badge), `createTacticalButton` (stroke-framed CTA with button juice), `createRarityCard` (`RarityStrip` left bar + hairline rarity stroke), upgraded `createModalShell` (`2px` header accent line + `X` close + `UIScale` reset).')
[void]$sbFigma.AppendLine('- **HUD Safe-Area & Zero-Overlap:** 2x4 `NavTileGrid` under `StatsCard`, `BossIntroBanner` dynamically positioned at `safeY >= 178` with temporary `TutorialBanner` suppression (`0 px` overlap).')
[void]$sbFigma.AppendLine('- **Figma Sync Status:** Luau implementation & Obsidian spec active in Overhaul 34; remote `use_figma` write sync on `JuubDfACDqANXvU8ZThQgF` deferred due to Figma Starter-plan rate limit.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Figma Frames (`01` .. `10`) -> Luau UI Mapping')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('| Frame | Name | Primary Luau Module(s) | Key Remotes |')
[void]$sbFigma.AppendLine('| :--- | :--- | :--- | :--- |')
[void]$sbFigma.AppendLine('| **01** | Core HUD & Topbar | [[MainHud]], [[ActionFeedHud]], [[ComboBannerHud]] | [[StateSync]], [[TitanStateSync]], [[ActionFeed]] |')
[void]$sbFigma.AppendLine('| **02** | Tactical Radar & Minimap | [[MinimapHud]] | [[CoreAlarmState]], [[WorldEventState]] |')
[void]$sbFigma.AppendLine('| **03** | Upgrade Forge & Shop | [[ShopModal]] | [[BuyUpgrade]], [[BuyGadget]], [[BuyDockDefense]] |')
[void]$sbFigma.AppendLine('| **04** | Crate Roulette & Pity | [[CrateRouletteModal]] | [[RequestSpin]], [[SpinResult]] |')
[void]$sbFigma.AppendLine('| **05** | 3-Path Skill Tree & Rebirth | [[SkillTreeModal]] | [[UnlockSkill]], [[RespecSkills]], [[RequestRebirth]] |')
[void]$sbFigma.AppendLine('| **06** | Quests, Codes & Weekly Contracts | [[QuestAndCodesModal]] | [[ClaimQuest]], [[RedeemCode]], [[ContractSync]], [[ClaimContract]] |')
[void]$sbFigma.AppendLine('| **07** | Scrap Pass (30 Tiers) | [[SeasonPassModal]] | [[ClaimPassTier]] |')
[void]$sbFigma.AppendLine('| **08** | Relics, Titles & Dock Skins | [[CustomizationModal]] | [[CraftRelic]], [[EquipRelic]], [[EquipTitle]], [[BuyOrEquipDockSkin]] |')
[void]$sbFigma.AppendLine('| **09** | Trading, Index & Daily Streak | [[TradeModal]], [[IndexModal]], [[DailyRewardModal]] | [[TradeAction]], [[TradeUpdate]], [[ClaimDailyReward]] |')
[void]$sbFigma.AppendLine('| **10** | Settings, Audio & Graphics | [[SettingsModal]], [[UiTheme]] | [[PlayEmote]], [[WeatherState]] |')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Related Design Notes')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- [[Blender_Assets_Overview]] — 3D PBR Blender pipeline (128 `.fbx` hero assets)')
[void]$sbFigma.AppendLine('- [[06_Overhaul_Log]] — Visual & UI evolution across Overhauls 18–64')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 35 — Full Modal Suite & Tactical Radar Polish')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Remaining Modals Migrated:** [[CustomizationModal]] (`740x410`, `ACCENT_MAGENTA`, `createRarityCard` for Dock Skins & Achievements/Titles) and [[SettingsModal]] (`460x404`, `ACCENT_CYAN`, `createRarityCard` + `createTacticalButton` for Audio/VFX/Shake/Damage-Number toggles).')
[void]$sbFigma.AppendLine('- **HUD & Radar Polish:** Top-right `StyleTopBtn` (`◈ STYLE`) and `SettingsTopBtn` (`⚙`) unified to `BG_GLASS` + `46px` height in [[MainHud]]; [[MinimapHud]] upgraded to `BG_GLASS`, `ACCENT_CYAN` hairline stroke, inner range ring, and crosshairs.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 36 — 15/15 Industrial Cyber-Salvage UI Completion')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **100% UI Suite Coverage:** Migrated [[ActionFeedHud]] (`BG_GLASS`, `RADII.MD`/`SM`, `STROKES.HAIRLINE`, left `AccentStrip`, `TextTruncate.AtEnd`, zero-overlap `Y=76` right rail) and [[ComboBannerHud]] (`BG_GLASS`, `BG_VOID` text stroke, `STROKES.ACCENT`, collision-free `Y=196`).')
[void]$sbFigma.AppendLine('- **Micro-Polish & Telegraphing:** Fixed `RarityStrip` text offset (`+6px`) in [[SettingsModal]] and added `RailgunOverchargePill` (`⚡ RAILGUN OVERCHARGE BEREIT`) in [[MainHud]] during active `TitanStaggerState`.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 37 — CombatStatusPillTray & Contracts Header')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Unified Status Pill Tray:** Added horizontal `CombatStatusPillTray` above `GadgetHotbar` in [[MainHud]] (`0 px` overlap across `16:9` and `1920x477`) and upgraded the Contracts header in [[QuestAndCodesModal]] (`BG_GLASS`, `ACCENT_GOLD`, safe glyphs).')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 38 — ShieldBreakPill Escalation Indicator')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Shield Break Pill:** Added `ShieldBreakPill` (`⚡ SHIELD BREAK +20%`) inside `CombatStatusPillTray` in [[MainHud]] synced via `ShieldBreakUntil` / `TitanShieldState` (`0 px` overlap).')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 39 — SynergyOverdrivePill & Dynamic Tray Scaling')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Synergy Overdrive Pill:** Added `SynergyOverdrivePill` (`⚡ SYNERGY OVERDRIVE +25%` with live countdown) and dynamic `combatTrayScale` in [[MainHud]] `CombatStatusPillTray` (`0 px` overlap with all 3 pills active simultaneously on `16:9` and `1920x477`).')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 40 — Milestone Zero-Overlap, Ultrawide (1920x477) & Glyph Audit')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Full Safe-Area Audit:** Hardened [[MainHud]] and [[UiTheme]] across `1920x1080`, `1920x477`, and mobile viewports (`CombatStatusPillTray` left-dock fallback, `AerialReadyPill`, `ActionFeedFrame`, `TacticalRadar`, `ComboBannerPill`, `BossIntroContainer`, `TextTruncate.AtEnd`, 100% Windows/Gotham-safe glyphs).')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 41 — Tier IV–V Endgame Bossbar Badge & IndexModal')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Endgame Tier Visuals:** Added `EndgameTierBadge` (`◆ TIER IV` in `ACCENT_MAGENTA` / `★ TIER V` in `ACCENT_GOLD`) inside `titanFrame` in [[MainHud]] (`0 px` overlap) and added Tier 4–5 entries in [[IndexModal]] (`18` total entries, `ClipsDescendants`, `TextTruncate.AtEnd`).')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 42 — MonumentPrestigePill (4-Pill Tray)')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Monument Prestige Pill:** Added `MonumentPrestigePill` (`★ PRESTIGE +15%` with live countdown, `LayoutOrder = 4`) inside `CombatStatusPillTray` via module-level `_initMonumentPrestigePill` in [[MainHud]] (`0` new `init()` registers, `0 px` overlap).')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 43 — MagneticSurgeBanner Hazard Telegraph')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Magnetic Surge Banner:** Added `_initMagneticSurgeBanner` in [[MainHud]] (`440x24`, `TextTruncate.AtEnd`, `⚡ MAGNETIC SURGE — LÄDT AUF!` / `⚡ MAGNETIC SURGE — AB IN DIE LUFT (+20%)!`, `0 px` overlap on `16:9` and `1920x477`).')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 44 — 4-Pill Ultrawide Stress Audit & TextTruncate Hardening')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Milestone 90 UI Audit:** Hardened simultaneous 4-pill `CombatStatusPillTray` (`980px` -> `combatTrayScale` `0.541` on `1920x477` + `_setOverheatZonePillVisible` calling `_layoutBottomPills()`), `TextTruncate.AtEnd` on `UiTheme.createTacticalButton`, and 100% Windows/Gotham-safe glyphs across [[MainHud]] and [[UiTheme]].')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 45 — Tier 4–5 Endgame Attack Banner & Counter-Strike HUD')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Endgame Attack Telegraph Banner:** Added module-level `_initEndgameAttackBanner` in [[MainHud]] (`0` new `init()` locals, `BG_GLASS`, `ACCENT_MAGENTA`/`ACCENT_GOLD`/`ACCENT_CYAN`, whitelist glyphs only) below `MagneticSurgeBanner` with zero overlap across `16:9` and `1920x477`, live countdown for `VoidPull` / `SolarFlareSweep`, and `⚡ COUNTER-STRIKE +25%` buff state.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 46 — Boss-Rush Banner HUD')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Boss-Rush Telegraph Banner:** Added module-level `_initBossRushBanner` in [[MainHud]] (`0` new `init()` locals, `BG_GLASS`, `ACCENT_GOLD`/`ACCENT_MAGENTA`/`ACCENT_SUCCESS`, whitelist glyphs `★`/`✓`, escaped `%%`) below `EndgameAttackBanner` with zero overlap across `16:9` and `1920x477`, live 3-stage countdown (`★ BOSS RUSH 1/3..3/3 — +35% CASH`), and Victory banner state.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 47 — Multi-Banner Ultrawide (1920x477) Hardening')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Simultaneous 3-Banner Stack Audit:** Hardened `_layoutTopBanners`, `_layoutAerialReadyPill`, `_layoutCombatStatusPillTray`, and `_computeSafeBossIntroY` in [[MainHud]] so `MagneticSurgeBanner`, `EndgameAttackBanner`, and `BossRushBanner` dock cleanly without overlapping `GadgetHotbar`, `TacticalRadar`, or `BossIntroContainer` on `16:9` and `1920x477` ultrawide.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 48 — AAA PBR MaterialStatus Card in SettingsModal')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **PBR Status Indicator:** Added `PbrMaterialsStatusCard` (`◈ AAA PBR MATERIALS: AKTIV (4 SETS)`) in [[SettingsModal]] using [[UiTheme]] `createRarityCard`, `TextTruncate.AtEnd`, and dynamic `MaterialService` detection.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 50 — Finisher-Chain Badge HUD')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Finisher-Chain Telemetry Badge:** Added module-level `_initFinisherChainBadge` in [[MainHud]] (`0` new `init()` locals, `BG_GLASS`, `ACCENT_AMBER`/`ACCENT_MAGENTA`/`ACCENT_GOLD`, whitelist glyphs `⚡`/`★`, escaped `%%`) integrated cleanly into `_layoutTopBanners` and `1920x477` side-dock fallback.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 51 — Bazaar Flash-Deal Ticker HUD')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Flash-Deal Ticker Pill:** Added module-level `_initFlashDealTicker` in [[MainHud]] (`0` new `init()` locals, `FlashDealTickerPill` at `(274, 58)` `380x28`, `BG_GLASS`, `ACCENT_GOLD`, `TextTruncate.AtEnd`, `0 px` overlap on `16:9` & `1920x477`).')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 52 — Figma Education Sync & 6-Set PBR SettingsModal')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Figma Education Design System & FigJam Architecture:** Created `SCRAP TITAN — Industrial Cyber-Salvage Design System` (`HEEPobDMouKhQzOJZkfeWI`, `21` `UiTheme` variables + `1920x1080` & `1920x477` HUD spec frames) and FigJam architecture diagram (`JWXT6pKBJm2fcCA0KyuWJT`).')
[void]$sbFigma.AppendLine('- **Dynamic PBR Set Counter:** Updated `PbrMaterialsStatusCard` in [[SettingsModal]] to dynamically report `◈ AAA PBR MATERIALS: AKTIV (6 SETS)`.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 53 — IndexModal Mutation Mastery Header')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Mutation Mastery Header Bar:** Added live `MutationMasteryBar` (`◆ MUTATION MASTERY: %d GEBROCHEN (+%d%% DMG | TOP: %s)`) in [[IndexModal]] synced via `MutationMasteryTotal`, `MutationMasteryBonusPct`, and `MutationMasteryLeader` (`0 px` overlap).')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 54 — Frontpage Design Bible, 5-Zone HUD & Button/Modal Juice')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Frontpage Strategy & UI Juice:** Added `docs/FRONTPAGE_DESIGN_BIBLE.md` (Top-10 Roblox 2026 Market Benchmark, Hook/USP, Core Loop, 5-Zone Blueprint), upgraded [[UiTheme]] (`stylePanel`, `addButtonJuice`, `createModalShell`, `animateCounter`), added 5-zone `ZoneIndicatorPill` + `HazardDeathFx` overlay in [[MainHud]], expanded [[MinimapHud]] (`WORLD_HALF_EXTENT = 260`, `HUB`/`Z1`..`Z4` badges), and added immediate Step-1 3D `TutorialGuideBeam` in [[TutorialController]].')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 55 & 56 — Zero-Clutter HUD, RareDropBanner & Glyph/Truncate Audit')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Zero-Clutter HUD & Modal Polish:** Moved `FlashDealTickerPill` to Top-Right (`280x26`), tightened Top-Center Bossbar+Cannons+Mutator stack to `90px` (`<= 92px`), added module-level `_initRareDropBanner` listening to [[RareDropBanner]] & [[HangarUpgradeFx]] in [[MainHud]], compacted `TutorialBanner` to a `440x36` chip in [[TutorialController]], and audited [[IndexModal]], [[SkillTreeModal]], [[ShopModal]], and [[SettingsModal]] for Windows/Gotham-safe glyphs and `TextTruncate.AtEnd`.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 57 & 58 — QAOpenModal API, Hangar Showcase Terminal & Modal Conversion Polish')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Modal Conversion & Deterministic QA:** Added `_initQaModalListener` (`QAOpenModal` attribute) and `MainHud.openModalForTest` in [[MainHud]], plus modal conversion polish across [[ShopModal]], [[CrateRouletteModal]], [[IndexModal]], [[SkillTreeModal]], and [[SettingsModal]].')
[void]$sbFigma.AppendLine('- **Diegetic Hangar Showcase Terminal:** Added `HangarHypePrompt` (`★ HYPE / SALUTE`) and live `★ HYPES: %d` SurfaceGui counter in [[DockVisualProgressionService]] synced via [[HangarHypeFx]].')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 59 & 60 — FastTravelModal, RaidMvpBanner & 100% LightInfluence = 0 Compliance')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **6-Destination Fast Travel Modal:** Added [[FastTravelModal]] (`SalvageCitadel`, `DeepPit`, `RustCanyon`, `MoltenFoundry`, `ReactorCore`, `AbyssalGraveyard`) wired to [[ZoneFastTravelService]] via [[RequestFastTravel]] and [[FastTravelFx]].')
[void]$sbFigma.AppendLine('- **Co-op Raid MVP Banner & BillboardGui Audit:** Added [[RaidMvpBanner]] in [[MainHud]] / [[RaidRewardService]] and enforced `100%` `BillboardGui` `LightInfluence = 0` compliance across all 5 lighting zones.')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 61 & 62 — DroneFusionModal, FtueGuideController & 5-Zone Lighting Clarity')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Drone Fusion Modal & Fleet UI:** Added [[DroneFusionModal]] wired to [[DroneFusionService]] via [[RequestDroneFusion]] and [[DroneFusionFx]].')
[void]$sbFigma.AppendLine('- **0–30s Golden Path & 5-Zone Lighting Clarity:** Added [[FtueGuideController]] for first-30-seconds onboarding and upgraded 5-zone lighting clarity in [[LightingController]].')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('## Overhaul 63 & 64 — VolatileCargoChip, ServerBountyChip & 14-Check QA Fortress')
[void]$sbFigma.AppendLine('')
[void]$sbFigma.AppendLine('- **Volatile Extraction & Server Bounty HUD Chips:** Added `VolatileCargoChip` (wired to [[ExtractionRiskService]] & [[ExtractionJackpotFx]]) and `ServerBountyChip` (wired to [[ServerBountyService]] & [[ServerBountySync]]) in [[MainHud]].')
[void]$sbFigma.AppendLine('- **14-Check QA Fortress:** Extended `tests/run_all.luau` with Checks 12–14 (`0 Packages.Trove` references, `UiTheme.COLORS.*` token validator, and `src/client/` tofu-box glyph whitelist).')
[void]$sbFigma.AppendLine('')

Write-Utf8File -Path (Join-Path $VaultRoot '05_Assets_Design\Figma_Design_System.md') -Content $sbFigma.ToString()

# ---------------------------------------------------------------------------
# 10. Generate 06_Overhaul_Log.md
# ---------------------------------------------------------------------------
$sbLog = New-Object System.Text.StringBuilder
[void]$sbLog.AppendLine('---')
[void]$sbLog.AppendLine('tags: [changelog, overview]')
[void]$sbLog.AppendLine('layer: docs')
[void]$sbLog.AppendLine('status: active')
[void]$sbLog.AppendLine('---')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('# ScrapTitan Overhaul Log (18–64)')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('> Chronological architecture log of AAA Overhauls 18 through 64. Return to [[00_Dashboard]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 63 & 64 — Volatile Extraction Greed Engine, Armor-Shear Destruction, Live Server Bounties, Squad-Link, 14-Check QA Fortress & 128 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Volatile Extraction Greed Engine:** Added [[ExtractionRiskService]] (3D `VolatileCargoTank`, 4 `ZoneExtractionPods`, [[ExtractionJackpotFx]]) and `VolatileCargoChip` in [[MainHud]].')
[void]$sbLog.AppendLine('- **Live Server Bounties & Squad-Link:** Added [[ServerBountyService]] (`ServerBountyBoardStation`, [[ServerBountySync]], `ServerBountyChip` in [[MainHud]]) and [[SquadLinkFx]] co-op tether VFX.')
[void]$sbLog.AppendLine('- **Armor-Shear Destruction & Speedline Juice:** Added [[ArmorShearFx]], [[TitanCollapseFx]], and `SpeedlineVfx` (`MAX_SPEEDLINE_BARS = 12`) in [[CombatVfxController]].')
[void]$sbLog.AppendLine('- **14-Check QA Fortress & 128 Blender PBR Assets:** Expanded `tests/run_all.luau` to 14 checks (Checks 12–14: `Packages.Trove`, `UiTheme.COLORS.*`, tofu-box glyph whitelist), added `O63_SMOKE_PASS` (`26/26`) in [[AdminTestService]], and added 3 Blender PBR assets (`ZoneExtractionPodRig.fbx`, `TitanArmorPlateDebris.fbx`, `ServerBountyHoloBoard.fbx` — `128` `.fbx` total).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 61 & 62 — Plasma Exo-Cutter Combat Feel, Drone Fusion Fleet, 0–30s Golden Path, Server Overdrive Spectacle & 125 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Plasma Exo-Cutter Combat Feel:** Added [[ExoCutterVisualService]] and [[CutterBeamFx]] for responsive plasma cutter rig and beam VFX feedback.')
[void]$sbLog.AppendLine('- **Drone Fusion Fleet:** Added [[DroneFusionService]] and [[DroneFusionModal]] wired via [[RequestDroneFusion]] and [[DroneFusionFx]].')
[void]$sbLog.AppendLine('- **0–30s Golden Path & 5-Zone Lighting Clarity:** Added [[FtueGuideController]] for 0–30s onboarding and upgraded 5-zone atmospheric clarity in [[LightingController]].')
[void]$sbLog.AppendLine('- **Server Overdrive Spectacle & 125 Blender PBR Assets:** Added [[ServerOverdriveService]] + [[ServerOverdriveFx]], `O61_SMOKE_PASS` (`25/25`) in [[AdminTestService]], and 3 new Blender PBR assets (`PlasmaExoCutterRig.fbx`, `FusionDroneCorePod.fbx`, `ServerOverdriveBeacon.fbx` — `125` `.fbx` total).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 59 & 60 — AAA Mesh Polish, Boss Choreography, Co-op Raid MVP, 6-Zone Fast Travel & 122 Blender PBR Assets')
[void]$sbLog.AppendLine('- **AAA Mesh Polish & PBR Auto-Mapping:** Extended [[AssetRegistry]] (`applyIndustrialPbrMaterials` + `alignBottom` / `maxExtent` in `cloneVisual`) and audited `100%` `BillboardGui` `LightInfluence = 0` compliance across world and UI.')
[void]$sbLog.AppendLine('- **Boss Attack Choreography, Stagger Kneel & Phase-2 Enrage:** Extended [[TitanRigAnimator]] with telegraphed boss attack choreography (`BossTelegraphFx`), `BossCounterWindowUntil` stagger kneel pose + pulsing weakpoint glow, and `TitanEnrageActive` Phase-2 Enrage (`< 40%` integrity torso tremor + crimson-magenta conduit/eye pulse).')
[void]$sbLog.AppendLine('- **Co-op Raid MVP & Top-3 Rewards:** Added [[RaidRewardService]] tracking live Titan damage (`RaidTopSummary`, `RaidTotalDamage`, `LastRaidMvpName`) and awarding Top-3 bonus cash (`+35%` / `+20%` / `+10%`), `#1` Free Crate-Spin, [[LootOrbBurst]], and server-wide [[RaidMvpBanner]].')
[void]$sbLog.AppendLine('- **6-Destination Zone Fast Travel & 122 Blender PBR Assets:** Added [[ZoneFastTravelService]] (`Workspace.ZoneFastTravelPads`, [[SecurityAudit]] rate-limiter, `CarryingCore` guard) + [[FastTravelModal]] ([[RequestFastTravel]] / [[FastTravelFx]]), `O59_SMOKE_PASS` (`24/24`) in [[AdminTestService]], and 3 new Blender PBR assets (`FastTravelTeleporterPad.fbx`, `PhaseTwoEnrageCore.fbx`, `RaidMvpTrophyHolo.fbx` — `122/122` synced to Open Cloud & hydrated).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 57 & 58 — Colossus Awakening, Exo-Suit Evolution, Hangar Showcase Hype, Modal Conversion Polish & 119 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Colossus Awakening & 2.5x Counter Window:** Extended [[TitanBossAttackService]] with 3 telegraphed boss attacks (`MoltenSlagSlam`, `OrbitalArcBarrage`, `AbyssalCorePulse` via [[BossTelegraphFx]]) and `BossCounterWindowUntil` (`2.5x` Titan damage + `+6` bonus Magnet-Loot-Orbs in [[SalvageService]]), rendered by [[CombatVfxController]].')
[void]$sbLog.AppendLine('- **Exo-Suit Evolution & 3D Core Carry:** Added [[ExoVisualService]] (4-tier torso-welded Exo-Pack progression: `Rookie Scrap Pack` -> `Foundry Mk.II Rig` -> `Plasma Overclock Pack` -> `Apex Rebirth Overlord`), 3D `CarriedCoreVisual` (`CoreSphere` + dual `EnergyRing`s + `CoreGlow`) and [[CoreExtractionCelebration]] in [[CarryService]].')
[void]$sbLog.AppendLine('- **Hangar Showcase Hype, Modal Polish & Wave 3 Audio:** Added Hangar Showcase Terminal (`★ HYPE / SALUTE`, `HangarHypeCount`, [[HangarHypeFx]], [[SecurityAudit]] limiter) in [[DockVisualProgressionService]], `QAOpenModal` / `MainHud.openModalForTest` in [[MainHud]], Asphalt Wave 3 SFX (`BossTelegraph`, `OrbPickupChime`, `HangarTierUp` in [[AsphaltAudioAssets]] + `playHypeFanfare` in [[FeedbackController]]), and `O57_SMOKE_PASS` (`23/23`) in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **119 Blender PBR Assets:** Exported `ApexExoPackUnit.fbx`, `ColossusBossWeakpointCore.fbx`, and `HangarShowcaseTerminal.fbx` via Blender 5.3 (`119` `.fbx` total, 119/119 parity in [[AssetRegistry]] & `docs/ASSET_IMPORT_MAP.md`).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 55 & 56 — Living World, Visible 4-Tier Hangar Rebuild, Magnet-Loot-Orbs, Zero-Clutter HUD & 116 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Living 5-Zone World & Zone Gameplay:** Added [[ZoneGameplayService]] (`Workspace.ZoneWrecks` with 13 grounded multi-part wrecks across Zones 1–4, `LightInfluence = 0` HP bars, `18s` respawn & mutation rolls; 3 monumental `ZonePortal`s `ZoneGate_MoltenFoundry` `1.8x`, `ZoneGate_ReactorCore` `2.5x`, `ZoneGate_AbyssalGraveyard` `3.5x`; 10 grounded Express `JumpPad`s), upgraded Zone 3/4 materials, fill/rim lights & CollectionService tags in [[WorldZonesService]], integrated `ZoneWrecks` targeting in [[CutterController]] & [[SalvageService]], and added `O55_SMOKE_PASS` (`22/22`) in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Visible 4-Tier Hangar Rebuild:** Added [[DockVisualProgressionService]] (`Workspace.DockVisualProgression` 4-tier Titan-Rebuild & Hangar assemblies from T1 Rookie Scrap Bay to T4 Apex Overlord Hangar with `LightInfluence = 0` nameplate and [[HangarUpgradeFx]] remote) wired into [[DockService]].')
[void]$sbLog.AppendLine('- **World Animator, Magnet-Loot-Orbs & Lighting:** Added [[WorldAnimatorController]] (`CollectionService`-driven `AnimTurbineRing`, `AnimMagmaCascade`, `AnimAbyssalCrystal`, `AnimWarningBeacon`, `0 GetDescendants()` in `Heartbeat`, `LowVfxMode`-guarded), upgraded `ReactorCore` & `AbyssalGraveyard` atmosphere in [[LightingController]], and added Magnet-Loot-Orbs (`MAX_LOOT_ORBS = 20 <= 24`, quadratic Bezier arc via [[LootOrbBurst]]) + `playOrbPickupChime` in [[CombatVfxController]] & [[FeedbackController]].')
[void]$sbLog.AppendLine('- **Zero-Clutter HUD & 116 Blender PBR Assets:** Tightened Top-Center Bossbar stack (`90px <= 92px`), moved `FlashDealTickerPill` Top-Right, added `_initRareDropBanner` ([[RareDropBanner]]) in [[MainHud]], compacted `TutorialBanner` in [[TutorialController]], audited glyphs/`TextTruncate.AtEnd` across modals, and exported `TitanRebuildBayGantry.fbx`, `ReactorPlasmaTurbine.fbx`, and `ZonePortalArchway.fbx` via Blender 5.3 (`116` `.fbx` total, 116/116 parity in [[AssetRegistry]] & `docs/ASSET_IMPORT_MAP.md`).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 54 — Frontpage Design Bible, 5-Zone World & Hazard Perimeter, UI/Lighting/Combat Juice & 113 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Frontpage Design Bible & 5-Zone World:** Created `docs/FRONTPAGE_DESIGN_BIBLE.md` (Top-10 Roblox 2026 Benchmark, Hook & USP, Core Loop, 5-Zone Map Blueprint). Added [[WorldZonesService]] (`SalvageCitadel`, `RustCanyon`, `MoltenFoundry`, `ReactorCore`, `AbyssalGraveyard` in `Workspace.ScrapTitanZones`), [[WorldHazardBoundaryService]] (`LethalLava`, `LethalVoltage`, void/OOB watchdog, `ScrapTitanBoundary`, `HazardDeathFx` remote in `Remotes`), expanded `HubFloor` piers in [[WorldBuilderService]], and added `O54_SMOKE_PASS` (`21/21`) in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **UI, Lighting & Combat Juice:** Upgraded [[UiTheme]] (`stylePanel`, `addButtonJuice`, `createModalShell`, `animateCounter`), [[MainHud]] (`_initZoneBannerHud`, `_initHazardDeathOverlay`), [[MinimapHud]] (`WORLD_HALF_EXTENT = 260`, zone badges), [[TutorialController]] (instant 3D guide beam & distance marker), [[LightingController]] (5-zone dynamic atmosphere/color-grading), [[FeedbackController]] (`impactPunch`, `playComboHitSfx`, `triggerHazardDeathFeedback`), and [[CombatVfxController]] / [[CutterController]] (`MAX_HIT_SPARK_BURSTS = 16 <= 24`).')
[void]$sbLog.AppendLine('- **113 Blender PBR Assets:** Exported `RustCanyonMechHand.fbx`, `MoltenFoundryCrucible.fbx`, and `AbyssalTitanRibArch.fbx` via headless Blender 5.3 (`113` `.fbx` total, 113/113 parity in [[AssetRegistry]] & `docs/ASSET_IMPORT_MAP.md`).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 53 — Weekly Mutation Mastery Codex, 11-Check Lune Suite, Luau-LSP Sweep & 110 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Weekly Mutation Mastery Codex:** Added [[MutationMasteryService]] (`Verrostet`, `Radioaktiv`, `Ueberladen`, `Abyssal`, `+5%..+20%` Mastery Bonus, `0` schema changes), diegetic `BazaarMutationCodexWall` (`MutationCodexGui` `LightInfluence = 0`, `MutationCodexPrompt` with `SecurityAudit` & `_mutationCodexLimiter`) + `SecurityAudit` hardening on 5 legacy prompts in [[WorldBuilderService]], live `MutationMasteryBar` in [[IndexModal]], and `O53_SMOKE_PASS` (`20/20`) in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **11-Check Lune Suite & Luau-LSP Sweep:** Extended `tests/run_all.luau` to `11/11` checks (Asphalt `34/34` ID parity & `12/12` `ProximityPrompt` security audit), fixed all `luau-lsp` strict errors in [[GadgetConfig]], [[Monetization]], and [[RelicConfig]], and verified `stylua --check` + `rojo build`.')
[void]$sbLog.AppendLine('- **110 Blender PBR Assets:** Exported `BazaarMutationCodexWall.fbx`, `AbyssalMutationVat.fbx`, and `ScrapTitanOverlordBanner.fbx` (`110` `.fbx` total, 110/110 parity in [[AssetRegistry]]), and verified `BazaarMutationCodexWall.fbx` via live Blender 5.3.0 MCP.')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 52 — Figma Education Sync, Asphalt PBR Wave 2 (6 Sets), Weather-Hazard Synergies & 107 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Asphalt PBR Wave 2 & Weather Synergies:** Synthesized and uploaded `ScrapCarbonAlloy` & `ScrapMoltenSlag` (`6` PBR sets / `24` textures in [[AsphaltPbrAssets]]) + `IonThunder` & `AcidHiss` (`10` SFX in [[AsphaltAudioAssets]]), extended [[PbrMaterialService]] to 6 `MaterialVariant`s, mapped `WeatherSynergyMode` buffs (`IonStorm`, `AcidRain`, `SolarEclipse`) across [[WeatherService]] & [[SalvageService]], placed `PitWeatherSensorArray_1..2` (`WeatherSensorGui` `LightInfluence = 0`) in [[WorldBuilderService]], updated [[SettingsModal]] (`6 SETS`), added IIFE `WeatherSynergyRing` pool (`<= 8`) in [[CombatVfxController]], and added `O52_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Figma Education & Blender 5.3 MCP:** Created Figma Design System (`HEEPobDMouKhQzOJZkfeWI`) + FigJam architecture (`JWXT6pKBJm2fcCA0KyuWJT`), exported `PitWeatherSensorArray.fbx`, `CarbonAlloyChassisRack.fbx`, and `SolarEclipseDish.fbx` (`107` `.fbx` total, 107/107 parity in [[AssetRegistry]]), and verified `PitWeatherSensorArray.fbx` via live Blender 5.3.0 MCP.')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 51 — Bazaar Flash-Deal Live-Ops Kiosk, 9-Check Lune Suite & 104 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Bazaar Flash-Deals Live-Ops System:** Added [[FlashDealService]] (`900s` rotation, `OVERCLOCKED CUTTER SURGE` / `MAGNETIC SALVAGE RUSH` / `CRATE BONUS DROP`, single-claim per rotation via [[PlayerDataService]]), diegetic `BazaarFlashDealKiosk` (`FlashDealGui` `LightInfluence = 0`, `FlashDealPrompt` with `SecurityAudit` & `_flashDealLimiter`) in [[WorldBuilderService]], `_initFlashDealTicker` in [[MainHud]], and `O51_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **9-Check Lune Suite & Build Verification:** Extended `tests/run_all.luau` to `9/9` checks (added `0 GetDescendants()` in frame loops, `MAX_* <= 24`, and `SurfaceGui.LightInfluence = 0`) and verified `rojo build` (`0` errors).')
[void]$sbLog.AppendLine('- **104 Blender PBR Assets:** Exported `BazaarFlashDealKiosk.fbx` and `DockPrestigeTrophyPedestal.fbx` via headless Blender 5.3 (`104` `.fbx` total, 104/104 parity in [[AssetRegistry]]).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 50 — MILESTONE 50: Weakpoint Finisher-Chain, Asphalt SFX Wave 2, Luau-LSP Config Hardening & 102 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Weakpoint Finisher-Chain System:** Added [[FinisherChainService]] (`10.0s` window, `0..5` stacks, `+8%` crit / `+6%` cash per stack, `⚡ APEX FINISHER CHAIN ×5! +40% CRIT` at max), wired into [[SalvageService]], diegetic `PitChainResonancePylon_1..2` (`ChainPylonGui` `LightInfluence = 0`) in [[WorldBuilderService]], `_initFinisherChainBadge` in [[MainHud]], IIFE-encapsulated `FinisherChainRing` pool (`MAX_FINISHER_CHAIN_RINGS = 8 <= 24`) in [[CombatVfxController]], and `O50_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Asphalt SFX Wave 2 & Luau-LSP Config Strictness:** Synthesized and uploaded 4 additional Ogg Vorbis SFX (`sfx_chain_hit.ogg`, `sfx_chain_apex.ogg`, `sfx_railgun_blast.ogg`, `sfx_shield_shatter.ogg`) to [[AsphaltAudioAssets]] + [[AudioEngineController]], and resolved all `luau-lsp` strict type errors in `AsphaltAudioAssets`, [[MutationConfig]], [[TitanConfig]], [[Upgrades]], and [[WorldEventConfig]].')
[void]$sbLog.AppendLine('- **102 Blender PBR Assets:** Exported `PitChainResonancePylon.fbx` and `MilestoneFiftyArch.fbx` via headless Blender 5.3 (`102` `.fbx` total, 102/102 parity in [[AssetRegistry]]).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 49 — Milestone 100 Blender PBR Assets, Custom Asphalt Industrial SFX & Lune Unit-Test Suite')
[void]$sbLog.AppendLine('- **Milestone 100 Blender PBR Asset & Landmark:** Modeled and exported `ScrapTitanCenturyCore.fbx` (`100` `.fbx` total, 100/100 parity in [[AssetRegistry]]), placed `ScrapTitanCenturyCore` in [[WorldBuilderService]] (Gold-Cyan `PointLight`s, `CenturyCoreGui` `LightInfluence = 0` outside `_hideModelParts`), and added Step `0n` (`O49_SMOKE_PASS`) in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Custom Asphalt Industrial SFX:** Synthesized 4 Ogg Vorbis SFX (`sfx_void_pull.ogg`, `sfx_solar_flare.ogg`, `sfx_counter_strike.ogg`, `sfx_boss_rush_horn.ogg`), uploaded 4/4 via `asphalt sync cloud`, created [[AsphaltAudioAssets]] (`resolveSoundId` fallback), and wired into [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **Lune Sub-Second Unit-Test Suite:** Added `tests/run_all.luau` (`lune run tests/run_all.luau`, 6/6 invariant checks) and integrated into `tools/release_gate.ps1` & `.github/workflows/ci.yml`.')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 48 — AAA PBR MaterialService, Asphalt Pipeline, Release Gate CI & 99 Blender PBR Assets')
[void]$sbLog.AppendLine('- **AAA PBR MaterialService & Asphalt Open Cloud:** Added [[AsphaltPbrAssets]] (`16` verified 1024x1024 PBR texture IDs) and [[PbrMaterialService]] creating 4 `MaterialVariant`s (`ScrapGunmetal`, `ScrapRustedPlate`, `ScrapHazardStripes`, `ScrapIndustrialGrate`) + global `SetBaseMaterialOverride`s before [[WorldBuilderService]] init, plus `ScrapIndustrialGrate` on `DockBridgeSpan_*` and Pit-Catwalk decks and `O48_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Release Gate CI, Workspace Laws & SettingsModal:** Added `.agents/rules/scraptitan-laws.md`, `tools/release_gate.ps1` (1-command gate with Asphalt whitelist & `selene`/`luau-lsp`), `.github/workflows/ci.yml`, and `PbrMaterialsStatusCard` in [[SettingsModal]].')
[void]$sbLog.AppendLine('- **99 Blender PBR Assets:** Modeled and exported `PbrMaterialFoundry.fbx`, `ArenaFloodlightGantry.fbx`, and `TitanSalvageCraneHook.fbx` via headless Blender 5.3 (`99` `.fbx` total, 99/99 parity in [[AssetRegistry]]).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 47 — 96/96 AssetRegistry Parity, World Clone Hardening & Multi-Banner HUD Audit')
[void]$sbLog.AppendLine('- **96/96 AssetRegistry Parity & Studio Import Checklist:** Verified 1:1 parity across all `96` `.fbx` exports and [[AssetRegistry]] (`0` missing, `0` orphans), audited live `ReplicatedStorage/Assets` (`25/96` imported), and added a 71-item prioritized Studio Bulk-Import Checklist in `docs/ASSET_IMPORT_MAP.md`.')
[void]$sbLog.AppendLine('- **World Clone Hardening & Smoke Test:** Added `_tryCloneAsset` / `_hideModelParts` hooks for `PitEndgameCounterNode_1..4`, `BazaarPrestigeSeasonTerminal`, `PitBossRushBeacon_1..2`, and `ApexBossRushGate` in [[WorldBuilderService]] preserving root `Screen` + `SurfaceGui` (`LightInfluence = 0`), plus Step `0l` (`O47_SMOKE_PASS`) in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Multi-Banner HUD & 17-Pool VFX Audit:** Hardened simultaneous 3-banner layout on `1920x477` ultrawide in [[MainHud]] and verified all 17 VFX pools `<= 24` with `0 GetDescendants()` in frame loops in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 46 — Replayable Boss-Rush Event, Prestige Season Terminal & 96 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Hourly 3-Stage Boss-Rush & Prestige Terminal:** Added [[BossRushService]] (`3600s` cycle, Tier 3 -> Tier 4 -> Tier 5 back-to-back waves, `300s` timer, `+35%` Cash / `+25%` Salvage-Speed bonus) wired into [[SalvageService]] and [[LeaderboardService]] (`getPrestigeSeasonSnapshot`), plus diegetic `BazaarPrestigeSeasonTerminal` (`PrestigeSeasonGui` `LightInfluence = 0`, `PrestigeSeasonPrompt` with `SecurityAudit` & rate-limiter), `PitBossRushBeacon_1..2`, and `ApexBossRushGate` in [[WorldBuilderService]] and `O46_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Boss-Rush HUD, VFX & Audio:** Added `_initBossRushBanner` in [[MainHud]], bounded `BossRushPulse` pool (`MAX_BOSS_RUSH_RINGS = 8 <= 24`) in [[CombatVfxController]], and `playBossRushStart` / `playBossRushStageEscalation` / `playBossRushVictory` (`rbxasset://sounds/` only) in [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **96 Blender PBR Assets:** Modeled and exported `BossRushBeacon.fbx`, `PrestigeSeasonObelisk.fbx`, and `ApexBossRushGate.fbx` via Blender 5.3 and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]] (`96` `.fbx` total).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 45 — Tier 4–5 Endgame Special Attacks, Counter-Nodes & 93 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Tier 4–5 Special Attacks & Counter-Nodes:** Added `VoidPull` (Tier 4) and `SolarFlareSweep` (Tier 5) in [[TitanBossAttackService]] with diegetic `PitEndgameCounterNode_1..4` (`CounterNodeGui` `LightInfluence = 0`, `EndgameCounterPrompt` with `SecurityAudit` & rate-limiter) in [[WorldBuilderService]], `+25%` Counter-Strike damage bonus (`8s`) in [[SalvageService]], and `O45_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Endgame Attack HUD, VFX & Audio:** Added `_initEndgameAttackBanner` in [[MainHud]], bounded `EndgameAttackRing` pool (`MAX_ENDGAME_ATTACK_RINGS = 12 <= 24`) in [[CombatVfxController]], and `playVoidPullTelegraph` / `playSolarFlareSweepTelegraph` / `playEndgameCounterDisrupt` (`rbxasset://sounds/` only) in [[AudioEngineController]]; cleared pre-existing `selene` warnings in [[SprintController]] and [[WorldEventService]].')
[void]$sbLog.AppendLine('- **93 Blender PBR Assets:** Modeled and exported `PitEndgameCounterNode.fbx`, `AbyssalVoidEmitter.fbx`, and `SolarFlarePylon.fbx` via Blender 5.3 and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]] (`93` `.fbx` total).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 44 — Sky Crane Landmarks, 15-Pool Hardening & 90 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Sky Crane Landmarks & 90-Asset Apex Core:** Placed `ArenaSkyCraneBoom_1..2`, `PitEmergencyJumpPad_1..4`, `HubMasterControlArch`, and `ScrapTitanApexTrophyCore` (with gold-cyan `PointLight`s) in [[WorldBuilderService]], plus full 11-stage `O32..O44_SMOKE_PASS` verification in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Milestone UI & 15-Pool Hardening:** Audited simultaneous 4-pill `CombatStatusPillTray` + `1920x477` Ultrawide layout + `TextTruncate.AtEnd` in [[MainHud]] and [[UiTheme]]; verified all 15 VFX pools `<= 24`, `0 GetDescendants()` in frame loops, and full `PlayerRemoving`/`TitanStateSync` cleanup in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **90 Blender PBR Assets Milestone:** Modeled and exported `ScrapTitanApexTrophyCore.fbx` via Blender 5.3 MCP and registered it in [[AssetRegistry]] and [[Blender_Assets_Overview]] (`90` `.fbx` total).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 43 — Magnetic Surge Aerial Hazard, Conveyor Chutes & 89 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Magnetic Surge Hazard & World Hooks:** Placed `PitMagneticArcCoil_1..4` (`setMagneticArcCoilsState`), `DockScrapConveyorChute_1..12`, and `BazaarNeonSignBanner_1..2` in [[WorldBuilderService]]; added periodic `Charging`/`Surge` overload cycle (`+20%` aerial/catwalk damage, fair ground impulse) across [[OverloadPhaseService]] and [[SalvageService]], plus `O43_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Magnetic Surge HUD & VFX/Audio:** Added `_initMagneticSurgeBanner` in [[MainHud]] and pooled Cyan-Violet `MagneticArc`s (`MAX_MAGNETIC_ARCS = 8 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) + `playMagneticSurge()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **89 Blender PBR Assets:** Modeled and exported `ArenaSkyCraneBoom.fbx`, `PitEmergencyJumpPad.fbx`, and `HubMasterControlArch.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 42 — Monument Prestige Pedestal, Server Milestone Buff & 86 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Monument Prestige Pedestal & Server Buff:** Placed `BazaarPrestigePedestal_1..2` (`MonumentPrestigeGui` `LightInfluence = 0`, `MonumentPrestigePrompt` with `setMonumentPrestigeHandler` & `updateMonumentPrestigeDisplay`) in [[WorldBuilderService]]; every 3rd Titan kill or milestone monument interaction triggers a server-wide `45.0s` `+15%` Cash / `+10%` Salvage-Speed buff across [[SalvageService]] and [[DockTrophyService]], plus `O42_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Prestige HUD & VFX/Audio:** Added `MonumentPrestigePill` (`★ PRESTIGE +15%`) in [[MainHud]] and pooled golden `PrestigePulse` (`MAX_PRESTIGE_PULSES = 8 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) + `playPrestigeChime()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **86 Blender PBR Assets:** Modeled and exported `PitMagneticArcCoil.fbx`, `DockScrapConveyorChute.fbx`, and `BazaarNeonSignBanner.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 41 — Tier 4–5 Endgame Titan Archetypes („ABYSSAL JUGGERNAUT“ & „SOLAR BEHEMOTH“), Core Expose Bonus & 83 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Endgame Boss Tiers & Core Expose Bonus:** Added `MK4_AbyssalJuggernaut` (Tier 4) and `MK5_SolarBehemoth` (Tier 5) in [[TitanConfig]], weighted spawn + `TitanEndgameTier` attribute in [[TitanSpawnerService]], `+15%` per broken weakpoint (capped at `+45%`) Core Expose Bonus in [[SalvageService]], and `O41_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Endgame HUD, Index & Spawn VFX/Audio:** Added `EndgameTierBadge` (`◆ TIER IV` / `★ TIER V`) in [[MainHud]], Tier 4–5 cards in [[IndexModal]], and pooled `EndgameAuraRing` (`MAX_ENDGAME_AURA_RINGS = 8 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) + `playEndgameBossSpawn()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **83 Blender PBR Assets:** Modeled and exported `TitanSolarCoreReactor.fbx`, `TitanAbyssalPauldron.fbx`, and `BazaarPrestigePedestal.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 40 — Arena Silhouette Landmarks, Milestone HUD/Pool Audit & 80 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Arena Silhouette Landmarks & Drone Pad Link:** Placed `TitanCoolingTower_1..2`, `DockDroneLandingPad_1..12` (linked unidirectionally to [[CompanionDroneService]] via `getDroneLandingPadPositions`), `PitEmergencyCatwalkGate_1..4`, and `ScrapTitanMonumentStatue` (with gold accent `PointLight`) in [[WorldBuilderService]], plus full `O32..O40_SMOKE_PASS` verification in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Milestone UI & VFX Pool Audit:** Completed `1920x477` Ultrawide/Mobile Zero-Overlap & Gotham-safe glyph audit in [[MainHud]] and [[UiTheme]]; verified all 12 VFX pools `<= 24`, `0 GetDescendants()` in `RenderStepped`/`Heartbeat`, and full `PlayerRemoving`/`TitanStateSync` cleanup in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **80 Blender PBR Assets Milestone:** Modeled and exported `ScrapTitanMonumentStatue.fbx` via Blender 5.3 MCP and registered it in [[AssetRegistry]] and [[Blender_Assets_Overview]] (`80` `.fbx` total).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 39 — Co-op Synergy Overdrive („SALVAGE LINK 2.0“), Steam Manifold Sync & 79 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Co-op Synergy Overdrive & Steam Manifolds:** Placed `PitSteamPipeManifold_1..4` (`setSteamManifoldState`), `BazaarHoloLeaderboard`, and `TitanDebrisCrusher` in [[WorldBuilderService]]; added server-authoritative `SYNERGY OVERDRIVE` (`12.0s` `+25%` damage/salvage speed, `+15%` cash, `20.0s` cooldown, Co-op/Extraction/Solo-Aerial triggers) across [[SalvageService]] and [[CoopExtractionService]], plus `O39_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Synergy HUD & VFX/Audio:** Added `SynergyOverdrivePill` (`⚡ SYNERGY OVERDRIVE +25%`) + `combatTrayScale` in [[MainHud]] and pooled Gold-Cyan `SynergyRing` (`MAX_SYNERGY_RINGS = 12 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) + `playSynergyOverdrive()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **79 Blender PBR Assets:** Modeled and exported `TitanCoolingTower.fbx`, `DockDroneLandingPad.fbx`, and `PitEmergencyCatwalkGate.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 38 — Shield Generator Break +20%, Hazard Siren Beacons & 76 Blender PBR Assets')
[void]$sbLog.AppendLine('- **Shield Generator Break & Hazard Sirens:** Placed `TitanOverloadShieldGen_1..3` (`setShieldGeneratorState`), `PitHazardSirenBeacon_1..4` (`setHazardSirensActive` for `Idle`/`Overload`/`Critical`), and `DockUpgradeWorkbench` in [[WorldBuilderService]], synced unidirectionally from [[TitanShieldService]] (`6.0s` `+20%` stackable Shield Break window), [[SalvageService]], and [[OverloadPhaseService]], plus `O38_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Shield Break HUD & VFX/Audio:** Added `ShieldBreakPill` (`⚡ SHIELD BREAK +20%`) in [[MainHud]] `CombatStatusPillTray` plus pooled `ShieldBreakShockwaveRing` (`MAX_SHIELD_BREAK_RINGS = 8 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded) and `playShieldBreak()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **76 Blender PBR Assets:** Modeled and exported `BazaarHoloLeaderboard.fbx`, `PitSteamPipeManifold.fbx`, and `TitanDebrisCrusher.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 37 — Core Extraction Pods, Live Contract Terminal, Status Pill Tray & 73 Blender PBR Assets')
[void]$sbLog.AppendLine('- **World Hero Hooks & Live Contract Terminal:** Placed `TitanCoreExtractionPod_1..N` (`triggerCoreExtractionPodPulse` from [[DockService]]), `PitAerialRingPylon_1..4`, and `BazaarContractTerminal` (`ContractTerminalGui` `LightInfluence = 0`, `ContractTerminalPrompt` with `setContractTerminalHandler` + `updateContractTerminalDisplay` from [[ContractService]]) in [[WorldBuilderService]], plus `O37_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **Status Pill Tray & Contracts UI:** Added horizontal `CombatStatusPillTray` above `GadgetHotbar` in [[MainHud]] and upgraded the Contracts header in [[QuestAndCodesModal]] (`BG_GLASS`, `ACCENT_GOLD`, Windows-safe glyphs).')
[void]$sbLog.AppendLine('- **Core Extraction VFX & Terminal Audio:** Added pooled `CoreExtractionBeam` (`MAX_EXTRACTION_BEAMS = 8 <= 24`, `LowVfxMode`-guarded) + `playCoreExtractionConfirm()` (`rbxasset://sounds/`, `MuteAudio`-guarded) and `ContractTerminalPrompt` -> `playTelemetryPing()` in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **73 Blender PBR Assets:** Modeled and exported `TitanOverloadShieldGen.fbx`, `DockUpgradeWorkbench.fbx`, and `PitHazardSirenBeacon.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 36 — Railgun Capacitor Charge Sync, 100% Industrial UI Suite, Overcharge Telegraph VFX & 70 Blender PBR Assets')
[void]$sbLog.AppendLine('- **World Hero Hooks & Railgun Capacitor Sync:** Integrated `PitRailgunCapacitorBank_West`/`East` (`setRailgunCapacitorState` for `Idle`/`Charging`/`Ready`/`Overcharged`), `TelemetryHoloProjector` above `ArenaTelemetryConsole`, and `DockRepairGantry` in [[WorldBuilderService]], synced unidirectionally from [[PitRailgunService]] and [[SalvageService]], plus `O36_SMOKE_PASS` in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **100% Industrial Cyber-Salvage UI Suite (15/15):** Migrated [[ActionFeedHud]] and [[ComboBannerHud]] to `BG_GLASS` / `STROKES` / `RADII`, fixed `RarityStrip` text padding in [[SettingsModal]], and added `RailgunOverchargePill` in [[MainHud]].')
[void]$sbLog.AppendLine('- **Railgun Overcharge Telegraph VFX & Audio:** Added pooled Gold-Cyan targeting beams (`MAX_RAILGUN_CHARGE_BEAMS = 4 <= 24`, `LowVfxMode`/`DisableCameraShake`-guarded, `0 GetDescendants()` in `Heartbeat`) + `playRailgunCharge()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **70 Blender PBR Assets:** Modeled and exported `TitanCoreExtractionPod.fbx`, `PitAerialRingPylon.fbx`, and `BazaarContractTerminal.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 35 — 3D Diegetic Telemetry Dashboard, Full Modal Suite Polish, Core Lock-On Telegraphing & 67 Blender PBR Assets')
[void]$sbLog.AppendLine('- **3D Diegetic Telemetry Dashboard (`ArenaTelemetryConsole`):** Upgraded `TelemetryConsoleGui` (`LightInfluence = 0`, `PixelsPerStud = 64`) in [[WorldBuilderService]] into a 3-zone live dashboard (Titan HP bar + parts/core status, Phase/Resonance/Mutator badge, and Geysir/Railgun/Co-op readiness strip) driven unidirectionally by [[TitanSpawnerService]], [[OverloadPhaseService]], and [[SalvageService]].')
[void]$sbLog.AppendLine('- **Full Modal Suite & HUD Micro-Polish:** Migrated [[CustomizationModal]] and [[SettingsModal]] to 100% O34/O35 Industrial Cyber-Salvage (`BG_GLASS`, `BG_ELEVATED`, `createRarityCard`, `createTacticalButton`, Windows-safe glyphs) and unified Top-Right `STYLE`/`Settings` + [[MinimapHud]] radar framing in [[MainHud]].')
[void]$sbLog.AppendLine('- **Core Lock-On Telegraphing & Terminal Audio:** Added pooled Cyan-Gold lock-on rings (`MAX_LOCKON_RINGS = 24`, `LowVfxMode`/`DisableCameraShake`-guarded, `0 GetDescendants()` in frame loops) + `playCoreLockOn()` / `playTelemetryPing()` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[CombatVfxController]] and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **67 Blender PBR Assets:** Modeled and exported `TelemetryHoloProjector.fbx`, `PitRailgunCapacitorBank.fbx`, and `DockRepairGantry.fbx` via Blender 5.3 MCP and registered them in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 34 — Industrial Cyber-Salvage UI Redesign, 2x4 Nav Grid, Unified Modals, Zero-Overlap Intro & Live Telemetry')
[void]$sbLog.AppendLine('- **Industrial Cyber-Salvage Design System (`UiTheme`):** Expanded [[UiTheme]] with `BG_VOID`, `BG_ELEVATED`, `BG_GLASS`, semantic accents (`ACCENT_CYAN`, `ACCENT_AMBER`, `ACCENT_GOLD`, `ACCENT_DANGER`, `ACCENT_SUCCESS`, `ACCENT_MAGENTA`), `RADII`, `STROKES`, `createNavTile`, `createTacticalButton`, `createRarityCard`, and upgraded `createModalShell` (documented in [[Figma_Design_System]]).')
[void]$sbLog.AppendLine('- **HUD Overhaul & Zero-Overlap Fix (`MainHud`):** Replaced the 8 stacked left-rail bars in [[MainHud]] with a `2x4` `NavTileGrid` (`88x42`), upgraded `StatsCard`, `GadgetHotbar`, and right-hand Action Cluster (`CUT [E]`, `MAGNET [F]`, `BOOST [SHIFT]`), and eliminated `BossIntroBanner` vs `SCHRITT 1/3` overlap via dynamic `safeY` + temporary `TutorialBanner` suppression.')
[void]$sbLog.AppendLine('- **Unified 8-Modal Suite:** Migrated [[ShopModal]], [[CrateRouletteModal]], [[IndexModal]], [[QuestAndCodesModal]], [[TradeModal]], [[SkillTreeModal]], [[DailyRewardModal]], and [[SeasonPassModal]] to unified `BG_GLASS`/`BG_ELEVATED` surfaces, `createRarityCard` rows, and `createTacticalButton` CTAs.')
[void]$sbLog.AppendLine('- **Live Arena Telemetry & Console Interaction:** Added HP-threshold updates (`100%`, `<=75%`, `<=50%`, `<40%` Overload, `<=15%` Kritisch) on `ArenaStatusPylon_1..2` with Stagger/Execution priority locks and an interactive `TelemetryConsolePrompt` on `ArenaTelemetryConsole` (`setTelemetryConsoleHandler` callback, `1.5s` rate limit, `<=16` studs check) across [[WorldBuilderService]], [[TitanSpawnerService]], and [[SalvageService]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 33 — Diegetic Arena Telemetry, Smooth Spotlight Sweeps, Dock Bridges & 64 Blender Assets')
[void]$sbLog.AppendLine('- **Diegetic Arena Telemetry (`ArenaStatusPylon_1..2`):** Cached `_arenaStatusPylons` and exported `updateArenaStatusPylons(title, detail, accentColor)` in [[WorldBuilderService]], driven unidirectionally by [[TitanSpawnerService]], [[OverloadPhaseService]], and [[SalvageService]].')
[void]$sbLog.AppendLine('- **Smooth Spotlight Sweeps & Audio Stinger:** Replaced hard spotlight snaps in [[WorldBuilderService]] with token-guarded `TweenService` sweeps (`0.45s` `Cubic` CFrame, `0.35s` `Quad` light/lens), paired with `playSpotlightSweep(mode)` (`rbxasset://sounds/`, `MuteAudio`-guarded) in [[AudioEngineController]] and [[CombatVfxController]].')
[void]$sbLog.AppendLine('- **Dock Bridges, Cable Gantries, Console & Smoke Test:** Added `DockBridgeSpan_1..4`, `OverheadCableGantry_1..4`, and `ArenaTelemetryConsole` (`LightInfluence = 0`) in [[WorldBuilderService]], plus `O33_SMOKE_PASS` verification in [[AdminTestService]].')
[void]$sbLog.AppendLine('- **64 Blender PBR Assets:** Added `DockBridgeSpan`, `OverheadCableGantry`, and `ArenaTelemetryConsole` in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 32 — Arena Spotlight Sync, Bazaar Gate Arch, Pit Entry Ramps & Combat Smoke Test')
[void]$sbLog.AppendLine('- **ARENA SPOTLIGHT SYNC:** Cached `_arenaFloodlights` (`Idle`, `Overload` pulse, `Stagger` cyan-gold `lookAt` titan focus, `Execution` 2.2s victory flash) in [[WorldBuilderService]], driven unidirectionally by [[OverloadPhaseService]] & [[SalvageService]].')
[void]$sbLog.AppendLine('- **Landmark Architecture & Sightlines:** Added `BazaarGateArch` (`INDUSTRIAL BAZAAR` `SurfaceGui` `LightInfluence = 0`), upgraded `PitEntryRamp_1..4` (safety guardrails + cyan sightline strips), and `ArenaStatusPylon_1..2` (`ARENA STATUS: ONLINE`) in [[WorldBuilderService]].')
[void]$sbLog.AppendLine('- **Combat Smoke Test & Hardening:** Added Studio-only `runCombatLoopSmokeTest` (`/smoketest`, 0 DataStore writes) in [[AdminTestService]], hardened `_handleOverloadPhaseState` (`geyserIndices` type guard) in [[CombatVfxController]], and verified zero-overlap HUD safe-areas in [[MainHud]].')
[void]$sbLog.AppendLine('- **61 Blender PBR Assets:** Added `BazaarGateArch`, `PitEntryRamp`, and `ArenaStatusPylon` in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 31 — Reactor Overheat Zone (+25%), Pit Power Conduits & Arena Floodlight Towers')
[void]$sbLog.AppendLine('- **Reactor Overheat Zone (+25%):** Active `OverloadPhase` in [[OverloadPhaseService]] triggers `WorldBuilderService.setPitGratesOverheated(true)` and grants `1.25x` melee damage inside `<= 22` studs of `TitanPitPedestal` in [[SalvageService]] (`isOverheatZone` on [[DamageNumber]], fiery `OVERHEAT +25%` badge in [[CombatVfxController]], `playOverheatCut` in [[AudioEngineController]], and zero-overlap `OverheatZonePill` in [[MainHud]]).')
[void]$sbLog.AppendLine('- **Pit Power Conduits & Floodlight Towers:** Added `PitPowerConduit_1..8`, `ArenaFloodlightTower_1..4` (`SpotLight`), and `ReactorOverheatCore` hook in [[WorldBuilderService]] with cached Idle-Cyan -> Overheat Plasma-Orange transitions.')
[void]$sbLog.AppendLine('- **58 Blender PBR Assets:** Added `PitPowerConduit`, `ArenaFloodlightTower`, and `ReactorOverheatCore` in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 30 — Stagger Execution (+35%), Overcharged Railgun Sync & Titan Reactor Pit Base')
[void]$sbLog.AppendLine('- **OVERCHARGED RAILGUN & STAGGER EXECUTION:** Firing `PitRailgun_West`/`East` during active `RESONANCE STAGGER` in [[PitRailgunService]] & [[SalvageService]] triggers `1.75x` railgun damage, `+1.5s` stagger extension (once per window), breach chain-sparks, and `isOvercharged` on [[RailgunFireVfx]]. Core detachment during stagger triggers `STAGGER EXECUTION` (`+35%` bonus loot/cash, `isStaggerExecution` on [[TitanCollapseFinisher]], `0.07s` hitstop, `ExecutionShockwaveRing` & `playStaggerExecution` in [[CombatVfxController]] & [[AudioEngineController]], Gold-Cyan `FinisherBanner` in [[MainHud]]).')
[void]$sbLog.AppendLine('- **Titan Reactor Pit Base & Reactive Resonance Nodes:** Replaced central pit floor in [[WorldBuilderService]] with `TitanPitPedestal`, `PitCoolingGrate_1..4`, `TitanAnchorClamp_1..4`, and reactive `StaggerResonanceNode_1..4` beams (`setResonanceNodesActive`) + `RailgunOverchargeCoil` turret hooks.')
[void]$sbLog.AppendLine('- **55 Blender PBR Assets:** Added `TitanPitPedestal`, `PitCoolingGrate`, and `RailgunOverchargeCoil` in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 29 — Co-op Resonance Stagger (1.5x), Heavy Railgun Turrets & Smelter Payout VFX')
[void]$sbLog.AppendLine('- **RESONANCE STAGGER (1.5x):** Dual `OVERCHARGE BREACH` hits (`3.5s` Co-op / `8.0s` Solo fallback, `14.0s` cooldown) in [[SalvageService]] & [[TitanSpawnerService]] trigger a `3.0s` `1.5x` stagger window synced via [[TitanStaggerState]], driving knee-buckle recoil in [[TitanRigAnimator]], `StaggerShockwaveRing` + `0.06s` hitstop + FOV sweep in [[CombatVfxController]], sub-bass drop + `0.95` haptics in [[AudioEngineController]], and `TitanStaggerBar` + `BreachLinkPill` in [[MainHud]].')
[void]$sbLog.AppendLine('- **Industrial Hazard Barriers, Heavy Railguns & Smelter Payout:** Replaced pit railings & railgun pedestals in [[WorldBuilderService]] & [[PitRailgunService]] (`PitHazardBarrier`, `PitRailgunTurret`, `StaggerResonanceNode`) and added `SmelterPayout` molten sparks + `PointLight` flare + metallic sizzle in [[DockService]].')
[void]$sbLog.AppendLine('- **52 Blender PBR Assets:** Added `PitRailgunTurret`, `PitHazardBarrier`, and `StaggerResonanceNode` in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 28 — Overcharge Breach Weakpoint Finisher, BoosterRing Aerial Extension & Dock Smelter')
[void]$sbLog.AppendLine('- **Aerial-Ring Extension & OVERCHARGE BREACH:** `AerialBoosterRing_1..4` triggers in [[WorldBuilderService]] extend active aerial windows (`+2.2s`, `6.0s` cap) via `SalvageService.extendAerialWindow` callback, while `MAX AERIAL x3` weakpoint/`OverloadHeatVent` hits in [[SalvageService]] trigger `OVERCHARGE BREACH` (`4.0s` cooldown, `+25%` damage/scrap, `isBreach` on [[DamageNumber]] & [[CutVfx]], triple `OverchargeBreachRing` + `0.045s` hitstop + `78.5` FOV in [[CombatVfxController]], spatial breach audio + `0.9` haptics in [[AudioEngineController]]).')
[void]$sbLog.AppendLine('- **Dock Smelter Hopper, Gantry Crane & Adaptive HUD:** Replaced flat dock sell pads & simple cranes in [[DockService]] with `ScrapSmelterHopper` (`SurfaceGui` payout flash + spark burst) and `DockCraneGantry`, plus viewport-safe `AerialReadyPill` & `BREACH READY` pulse in [[MainHud]].')
[void]$sbLog.AppendLine('- **49 Blender PBR Assets:** Added `DockCraneGantry`, `ScrapSmelterHopper`, and `OverchargeBreachCore` in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 27 — Aerial-Chain-Combo (1.6x -> 1.9x -> 2.2x), Industrial Catwalk Towers & Zipline Aerial Boost')
[void]$sbLog.AppendLine('- **Aerial-Chain-Combo System:** Escalating 5.5s airborne combo chain (`1.6x -> 1.9x -> 2.2x` damage, `15% -> 20% -> 30%` detach bonus) in [[SalvageService]], [[CombatVfxController]], [[AudioEngineController]], and [[MainHud]] via [[AerialBoostState]], [[DamageNumber]], and [[CutVfx]] (`MAX AERIAL x3` PitHologram flash).')
[void]$sbLog.AppendLine('- **Industrial Catwalk Towers & Zipline Anchor Rigs:** Replaced `Scaffold_1..4` with cross-braced guardrailed catwalk towers + amber worklights and upgraded Zipline anchors in [[WorldBuilderService]] (`AirborneBoostUntil` + [[AerialBoostState]] on Zipline ride/dismount).')
[void]$sbLog.AppendLine('- **46 Blender PBR Assets:** Added `ScaffoldCatwalkTower`, `ZiplineAnchorRig`, and `AerialComboBeacon` in [[AssetRegistry]] and [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 26 — Airborne High-Ground Cut 1.6x, Animated 4-Slot Dock Trophies & Visitor Inspect')
[void]$sbLog.AppendLine('- **Aerial Cut 1.6x Skill Loop:** Server-authoritative airborne detection in [[SalvageService]], [[OverloadPhaseService]], and [[WorldBuilderService]] (`JumpPad` / `SteamGeyser`) synced via [[AerialBoostState]], with `1.6x` damage, `+15%` detach bonus, `AERIAL 1.6x` VFX/Audio in [[CombatVfxController]] & [[AudioEngineController]], HUD countdown pill in [[MainHud]], and 4th weekly contract `aerial_ace` in [[ContractService]].')
[void]$sbLog.AppendLine('- **Animated 4-Slot Dock Trophies & Visitor Inspect:** 60-FPS trophy float/rotation in [[BazaarHubAnimator]] and rate-limited `ProximityPrompt` visitor inspection modal via [[InspectDockShowcase]] between [[DockTrophyService]] and [[MainHud]].')
[void]$sbLog.AppendLine('- **Arena Polish & 43 Blender Assets:** `IndustrialJumpPad`, `AerialBoosterRing`, and `TrophyAerialAce` registered in [[AssetRegistry]] and documented in [[Blender_Assets_Overview]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 25 — Titan Collapse Finisher, Dock Trophy Showcase & Automated Obsidian Vault')
[void]$sbLog.AppendLine('- **Collapse Finisher Sequence:** Dramatic Titan collapse finale synced via [[TitanCollapseFinisher]] between [[TitanSpawnerService]], [[BossCinematicController]], and [[AudioEngineController]].')
[void]$sbLog.AppendLine('- **Dock Trophy Showcase:** Persistent trophy display on player docks managed by [[DockTrophyService]] and [[TrophyShowcaseSync]].')
[void]$sbLog.AppendLine('- **Architecture Knowledge Graph:** Automated zero-dependency PowerShell vault generator producing this color-coded Obsidian Graph ([[00_Dashboard]], [[Blender_Assets_Overview]], [[Figma_Design_System]]).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 24 — 3-Stem Adaptive 3D Audio, Weekly Contracts & Endgame Titan Mutators')
[void]$sbLog.AppendLine('- **Adaptive 3D Audio:** Dynamic combat/alarm/ambient layering in [[AudioEngineController]] and [[Sounds]].')
[void]$sbLog.AppendLine('- **Weekly Contract Terminal:** Interactive hub terminal via [[ContractService]], [[ContractSync]], [[ClaimContract]], [[OpenContractBoard]], and [[QuestAndCodesModal]].')
[void]$sbLog.AppendLine('- **Endgame Titan Mutators:** High-stakes boss modifiers synced via [[TitanMutatorSync]] and [[MutationConfig]].')
[void]$sbLog.AppendLine('- **3D & UI Sync:** Expanded to 37 Blender PBR assets ([[Blender_Assets_Overview]]) and synced Figma frames ([[Figma_Design_System]]).')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 23 — Overload Phase (<40% HP), Steam Geysers & Living Bazaar Hub')
[void]$sbLog.AppendLine('- **Overload Phase:** Sub-40% HP mechanic with 3x Heat Vent and Steam Geyser hazards driven by [[OverloadPhaseService]] and [[OverloadPhaseState]].')
[void]$sbLog.AppendLine('- **Living Bazaar Hub:** Articulated NPC stations and 3D Hologram emitters orchestrated by [[NpcHubService]], [[WorldBuilderService]], [[BazaarHubAnimator]], and [[OpenHubStation]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 22 — Destructible Shoulder Cannons, Titan Rig Animator & Industrial Bazaar')
[void]$sbLog.AppendLine('- **Mortar Counterplay:** Destructible left/right shoulder cannons tracked by [[TitanBossAttackService]] and [[CannonStateSync]].')
[void]$sbLog.AppendLine('- **Titan Rig Animation:** Procedural boss animations driven by [[TitanRigAnimator]] and [[TitanAnimEvent]].')
[void]$sbLog.AppendLine('- **Clean Docks & Bazaar:** Upgraded player docks in [[DockService]] and expanded Blender asset set.')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 21 — Vivid Lighting, Co-op Synergy & Boss Intro Cinematics')
[void]$sbLog.AppendLine('- **Co-op Extraction Synergy:** Multi-player cutting bonus managed by [[CoopExtractionService]] and [[CoopSynergyState]].')
[void]$sbLog.AppendLine('- **Boss Intro Cinematics:** Camera fly-in and title card via [[BossCinematicController]] and [[BossIntroEvent]].')
[void]$sbLog.AppendLine('- **Visual Polish:** Floodlights and vivid atmosphere in [[LightingController]] plus Titan armor meshes.')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 20 — Smooth Terrain Canyon, Destructible Shield Pylons & Pit Railguns')
[void]$sbLog.AppendLine('- **Shield Pylons:** Destructible Titan shields via [[TitanShieldService]].')
[void]$sbLog.AppendLine('- **Mounted Pit Railguns:** Heavy arena counter-fire handled by [[PitRailgunService]] and [[RailgunFireVfx]].')
[void]$sbLog.AppendLine('- **Arena & HUD:** Smooth terrain canyon in [[WorldBuilderService]] and clean topbar layout in [[MainHud]].')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 19 — Achievements/Titles, Dock Skins & Supply Drops')
[void]$sbLog.AppendLine('- **Progression & Cosmetics:** [[AchievementService]] ([[AchievementConfig]], [[EquipTitle]]) and [[DockSkinService]] ([[DockSkinConfig]], [[BuyOrEquipDockSkin]]).')
[void]$sbLog.AppendLine('- **Dynamic Loot:** Arena supply drops via [[SupplyDropService]].')
[void]$sbLog.AppendLine('- **Blender & Figma:** Completed initial 25/25 PBR Blender meshes and Figma modal suite.')
[void]$sbLog.AppendLine('')
[void]$sbLog.AppendLine('## Overhaul 18 — Figma UI System, Bounty Hunting, Companion Drone & Dynamic Weather')
[void]$sbLog.AppendLine('- **UI Foundation:** Established [[Figma_Design_System]] and [[UiTheme]] across all modals.')
[void]$sbLog.AppendLine('- **PvP & Utility:** [[BountyService]], [[CompanionDroneService]], and tactical radar in [[MinimapHud]].')
[void]$sbLog.AppendLine('- **Dynamic Weather:** Industrial Sunset, Neon Smog Night, and Ion Storm cycles via [[WeatherService]] and [[WeatherState]].')
[void]$sbLog.AppendLine('')

Write-Utf8File -Path (Join-Path $VaultRoot '06_Overhaul_Log.md') -Content $sbLog.ToString()

# ---------------------------------------------------------------------------
# 11. Generate 00_Dashboard.md
# ---------------------------------------------------------------------------
$secAuditCount = @($services | Where-Object { $_.UsesSecurityAudit }).Count
$playerRemCount = @($services | Where-Object { $_.HasPlayerRemoving }).Count
$totalNotesPlanned = 1 + $services.Count + $clientModules.Count + $sortedRemotes.Count + $configs.Count + 2 + 1

$sbDash = New-Object System.Text.StringBuilder
[void]$sbDash.AppendLine('---')
[void]$sbDash.AppendLine('tags: [dashboard, overview]')
[void]$sbDash.AppendLine('project: ScrapTitan')
[void]$sbDash.AppendLine('overhaul: 64')
[void]$sbDash.AppendLine('status: active')
[void]$sbDash.AppendLine('---')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('# ScrapTitan — Architecture Knowledge Graph')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('> **Auto-generated** from `C:\Dev\Roblox\ScrapTitan` via `tools/generate_obsidian_vault.ps1`. Press `Ctrl + G` in Obsidian to explore the color-coded Graph View.')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('## Project KPIs')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('| Metric | Value | Notes |')
[void]$sbDash.AppendLine('| :--- | ---: | :--- |')
[void]$sbDash.AppendLine("| Total ``.luau`` Source Files | **$totalLuauCount** | Includes server/client bootstraps, services, controllers, UI, shared configs & network |")
[void]$sbDash.AppendLine("| Server Services (``01_Services``) | **$($services.Count)** | $secAuditCount with [[SecurityAudit]], $playerRemCount with ``PlayerRemoving`` cleanup |")
[void]$sbDash.AppendLine("| Client Controllers & UI (``02_Controllers_UI``) | **$($clientModules.Count)** | $($controllers.Count) Controllers + $($uiModules.Count) UI Modules |")
[void]$sbDash.AppendLine("| Network Remotes (``03_Remotes``) | **$($sortedRemotes.Count)** | Declared in ``src/shared/network/Remotes.luau`` |")
[void]$sbDash.AppendLine("| Shared Configs (``04_Config_Balancing``) | **$($configs.Count)** | Balancing, cosmetics, audio & asset registry |")
[void]$sbDash.AppendLine("| Blender ``.fbx`` Assets (``05_Assets_Design``) | **$($fbxFiles.Count)** | $importedAssetCount imported in Studio, $pendingAssetCount pending batch import |")
[void]$sbDash.AppendLine("| Total Vault Notes | **$totalNotesPlanned** | 100% automated cross-linked knowledge graph |")
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('## Core Gameplay Loop')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('```mermaid')
[void]$sbDash.AppendLine('flowchart LR')
[void]$sbDash.AppendLine('    A["Titan Spawn & Mutator"] --> B["Shield Pylons & Shoulder Cannons"]')
[void]$sbDash.AppendLine('    B --> C["Plasma Cutting & Overload Vent"]')
[void]$sbDash.AppendLine('    C --> D["Core Extraction & Core Alarm"]')
[void]$sbDash.AppendLine('    D --> E["Dock Socket & Passive Income"]')
[void]$sbDash.AppendLine('    E --> F["Sabotage / Defenses / Overcharge"]')
[void]$sbDash.AppendLine('    E --> G["Upgrades, Relics, Skills & Rebirth"]')
[void]$sbDash.AppendLine('    G --> A')
[void]$sbDash.AppendLine('```')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('### Core Loop Architecture Map')
[void]$sbDash.AppendLine('- **Spawn & Combat:** [[TitanSpawnerService]] -> [[TitanShieldService]] -> [[TitanBossAttackService]] -> [[OverloadPhaseService]] -> [[PitRailgunService]]')
[void]$sbDash.AppendLine('- **Cutting & Carry:** [[CutterController]] -> [[CutBreakGroup]] -> [[SalvageService]] -> [[CarryService]] -> [[CoopExtractionService]]')
[void]$sbDash.AppendLine('- **Alarm & Escape:** [[CoreAlarmService]] -> [[AnomalyService]] + [[CrawlerAiService]] -> [[DockService]] -> [[DockDefenseService]]')
[void]$sbDash.AppendLine('- **PvP & Economy:** [[SabotageController]] -> [[MagnetSnatch]] -> [[SabotageService]] | [[UpgradeService]] -> [[CraftingService]] -> [[RelicService]] -> [[RebirthService]]')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('## Vault Navigation (All 6 Sections)')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('### 1. Server Services (`01_Services/`)')
[void]$sbDash.AppendLine("Core entry points ($($services.Count) modules, bootstrapped by ``src/server/init.server.luau`` with $($serverInit.Requires.Count) requires):")
[void]$sbDash.AppendLine('- **Core Gameplay:** [[TitanSpawnerService]], [[SalvageService]], [[CarryService]], [[DockService]], [[CoreAlarmService]], [[OverloadPhaseService]]')
[void]$sbDash.AppendLine('- **Data & Security:** [[DataService]], [[PlayerDataService]], [[SecurityAudit]], [[AnalyticsService]], [[MonetizationService]]')
[void]$sbDash.AppendLine('- **World & Endgame:** [[WorldBuilderService]], [[WorldZonesService]], [[ZoneGameplayService]], [[ZoneFastTravelService]], [[RaidRewardService]], [[DockVisualProgressionService]], [[ExoVisualService]], [[ExoCutterVisualService]], [[DroneFusionService]], [[ServerOverdriveService]], [[ExtractionRiskService]], [[ServerBountyService]], [[WorldEventService]], [[ContractService]], [[DockTrophyService]], [[SkillTreeService]], [[RebirthService]]')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('### 2. Client Controllers & UI (`02_Controllers_UI/`)')
[void]$sbDash.AppendLine("Client runtime ($($controllers.Count) controllers + $($uiModules.Count) UI modules, bootstrapped by ``src/client/init.client.luau`` with $($clientInit.Requires.Count) requires):")
[void]$sbDash.AppendLine('- **Controllers:** [[CutterController]], [[SabotageController]], [[BossCinematicController]], [[AudioEngineController]], [[TitanRigAnimator]], [[BazaarHubAnimator]], [[WorldAnimatorController]], [[FtueGuideController]]')
[void]$sbDash.AppendLine('- **HUD & Modals:** [[MainHud]], [[UiTheme]], [[ShopModal]], [[SkillTreeModal]], [[QuestAndCodesModal]], [[CustomizationModal]], [[FastTravelModal]], [[DroneFusionModal]], [[MinimapHud]]')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('### 3. Network Remotes (`03_Remotes/`)')
[void]$sbDash.AppendLine("All **$($sortedRemotes.Count)** RemoteEvents declared in ``src/shared/network/Remotes.luau``:")
[void]$sbDash.AppendLine('- **High-Frequency Sync:** [[StateSync]], [[TitanStateSync]], [[CutBreakGroup]], [[CutVfx]], [[DamageNumber]], [[ActionFeed]]')
[void]$sbDash.AppendLine('- **Overhaul 23–64 Remotes:** [[OverloadPhaseState]], [[ContractSync]], [[TitanMutatorSync]], [[TitanCollapseFinisher]], [[TrophyShowcaseSync]], [[LootOrbBurst]], [[RareDropBanner]], [[HangarUpgradeFx]], [[BossTelegraphFx]], [[CoreExtractionCelebration]], [[HangarHypeFx]], [[RaidMvpBanner]], [[RequestFastTravel]], [[FastTravelFx]], [[CutterBeamFx]], [[RequestDroneFusion]], [[DroneFusionFx]], [[ServerOverdriveFx]], [[ArmorShearFx]], [[TitanCollapseFx]], [[ExtractionJackpotFx]], [[ServerBountySync]], [[SquadLinkFx]]')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('### 4. Config & Balancing (`04_Config_Balancing/`)')
[void]$sbDash.AppendLine("All **$($configs.Count)** shared configuration modules:")
[void]$sbDash.AppendLine('- [[GameInfo]], [[TitanConfig]], [[ToolTiers]], [[Upgrades]], [[MutationConfig]], [[AssetRegistry]], [[Sounds]], [[Monetization]]')
[void]$sbDash.AppendLine('- [[GadgetConfig]], [[SkillTreeConfig]], [[RelicConfig]], [[SeasonPassConfig]], [[DailyRewardConfig]], [[AchievementConfig]], [[DockSkinConfig]], [[WorldEventConfig]]')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('### 5. Assets & Design (`05_Assets_Design/`)')
[void]$sbDash.AppendLine('- [[Blender_Assets_Overview]] — Complete 3D PBR pipeline (`assets/blender/exports/*.fbx`) & Studio import status')
[void]$sbDash.AppendLine('- [[Figma_Design_System]] — UI/UX design tokens & Figma frames `01`..`10` (`JuubDfACDqANXvU8ZThQgF`)')
[void]$sbDash.AppendLine('')
[void]$sbDash.AppendLine('### 6. Overhaul Chronicle')
[void]$sbDash.AppendLine('- [[06_Overhaul_Log]] — Milestones & architectural changes across Overhauls 18–64')
[void]$sbDash.AppendLine('')

Write-Utf8File -Path (Join-Path $VaultRoot '00_Dashboard.md') -Content $sbDash.ToString()

# ---------------------------------------------------------------------------
# 12. Write .obsidian/graph.json with color-coded tag groups
# ---------------------------------------------------------------------------
$graphConfig = [ordered]@{
    'collapse-filter'       = $true
    'search'                = ''
    'showTags'              = $false
    'showAttachments'       = $false
    'hideUnresolved'        = $false
    'showOrphans'           = $true
    'collapse-color-groups' = $false
    'colorGroups'           = @(
        [ordered]@{
            query = 'tag:#server'
            color = [ordered]@{ a = 1; rgb = (Convert-HexToObsidianRgb '#f5a623') }
        },
        [ordered]@{
            query = 'tag:#client'
            color = [ordered]@{ a = 1; rgb = (Convert-HexToObsidianRgb '#26d9ff') }
        },
        [ordered]@{
            query = 'tag:#remote'
            color = [ordered]@{ a = 1; rgb = (Convert-HexToObsidianRgb '#b45cff') }
        },
        [ordered]@{
            query = 'tag:#config'
            color = [ordered]@{ a = 1; rgb = (Convert-HexToObsidianRgb '#3ad987') }
        },
        [ordered]@{
            query = 'tag:#asset'
            color = [ordered]@{ a = 1; rgb = (Convert-HexToObsidianRgb '#ff6b57') }
        }
    )
    'collapse-display'      = $true
    'showArrow'             = $true
    'textFadeMultiplier'    = 0
    'nodeSizeMultiplier'    = 1.05
    'lineSizeMultiplier'    = 0.9
    'collapse-forces'       = $true
    'centerStrength'        = 0.5
    'repelStrength'         = 12
    'linkStrength'          = 1
    'linkDistance'          = 240
    'scale'                 = 1
    'close'                 = $false
}

$graphJson = $graphConfig | ConvertTo-Json -Depth 6
Write-Utf8File -Path (Join-Path $VaultRoot '.obsidian\graph.json') -Content $graphJson

# ---------------------------------------------------------------------------
# 13. Verification: Note counts & 0 broken WikiLinks check
# ---------------------------------------------------------------------------
$generatedMd = @(Get-ChildItem -Path $VaultRoot -Recurse -Filter '*.md')
$actualBasenames = New-Object System.Collections.Generic.HashSet[string]
foreach ($f in $generatedMd) {
    [void]$actualBasenames.Add([System.IO.Path]::GetFileNameWithoutExtension($f.Name))
}

$brokenLinks = New-Object System.Collections.Generic.List[string]
$totalWikiLinks = 0

foreach ($f in $generatedMd) {
    $content = [System.IO.File]::ReadAllText($f.FullName)
    $linkMatches = [regex]::Matches($content, '\[\[([^\[\]\r\n]+)\]\]')
    foreach ($lm in $linkMatches) {
        $totalWikiLinks++
        $rawTarget = $lm.Groups[1].Value
        # Strip alias (|...) and heading (#...)
        $cleanTarget = ($rawTarget -split '\|')[0]
        $cleanTarget = ($cleanTarget -split '#')[0].Trim()
        if (-not $actualBasenames.Contains($cleanTarget)) {
            $relMd = $f.FullName.Substring($VaultRoot.Length).TrimStart('\', '/')
            [void]$brokenLinks.Add("$relMd -> [[$rawTarget]]")
        }
    }
}

$countRoot       = @(Get-ChildItem -Path $VaultRoot -Filter '*.md').Count
$countServices   = @(Get-ChildItem -Path (Join-Path $VaultRoot '01_Services') -Filter '*.md').Count
$countClient     = @(Get-ChildItem -Path (Join-Path $VaultRoot '02_Controllers_UI') -Filter '*.md').Count
$countRemotes    = @(Get-ChildItem -Path (Join-Path $VaultRoot '03_Remotes') -Filter '*.md').Count
$countConfigs    = @(Get-ChildItem -Path (Join-Path $VaultRoot '04_Config_Balancing') -Filter '*.md').Count
$countAssets     = @(Get-ChildItem -Path (Join-Path $VaultRoot '05_Assets_Design') -Filter '*.md').Count

Write-Host '============================================================'
Write-Host ' ScrapTitan Obsidian Knowledge Graph — Generation Summary'
Write-Host '============================================================'
Write-Host "Vault Path           : $VaultRoot"
Write-Host "Source .luau Scanned : $totalLuauCount"
Write-Host "Blender .fbx Scanned : $($fbxFiles.Count) ($importedAssetCount imported / $pendingAssetCount pending)"
Write-Host '------------------------------------------------------------'
Write-Host "Root Notes           : $countRoot (00_Dashboard.md, 06_Overhaul_Log.md)"
Write-Host "01_Services          : $countServices"
Write-Host "02_Controllers_UI    : $countClient ($($controllers.Count) controllers, $($uiModules.Count) UI)"
Write-Host "03_Remotes           : $countRemotes"
Write-Host "04_Config_Balancing  : $countConfigs"
Write-Host "05_Assets_Design     : $countAssets"
Write-Host "TOTAL .md NOTES      : $($generatedMd.Count)"
Write-Host '------------------------------------------------------------'
Write-Host "Total [[WikiLinks]]  : $totalWikiLinks"
Write-Host "Broken [[WikiLinks]] : $($brokenLinks.Count)"
Write-Host '============================================================'

if ($brokenLinks.Count -gt 0) {
    Write-Warning 'Broken WikiLinks detected:'
    foreach ($bl in $brokenLinks) {
        Write-Warning "  - $bl"
    }
    exit 1
}

Write-Host '[OK] Obsidian Vault generated and verified with 0 broken WikiLinks.'
