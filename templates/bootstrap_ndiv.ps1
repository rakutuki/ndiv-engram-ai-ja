# Never Die in Vain (NDIV) Japanese AI Eishi Pack Bootstrapper (v0.2.0-beta.5)
# Saved as UTF-8 with BOM + CRLF so Windows PowerShell 5.1 renders Japanese cleanly
# while pure-ASCII CRLF .bat trampolines avoid cmd.exe UTF-8 byte-seek corruption.

$ErrorActionPreference = "Stop"
try {
    [Console]::OutputEncoding = [System.Text.UTF8Encoding]::new($false)
    [Console]::InputEncoding  = [System.Text.UTF8Encoding]::new($false)
} catch {}

$PACK_VER = "v0.2.0-beta.5"
$REQUIRED_ENGRAM_TAG = "v1.0.0"
$ENGRAM_ARCHIVE_URL = "https://github.com/rakutuki/engram-kernel-ai/archive/refs/tags/$REQUIRED_ENGRAM_TAG.tar.gz"
$PACK_RELEASE_ZIP_URL = "https://github.com/rakutuki/ndiv-engram-ai-ja/releases/download/$PACK_VER/NDIV_Engram_MuvLuv_JA_Pack_$PACK_VER.zip"

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$ParentDir = Split-Path -Parent $ScriptDir
if ((Split-Path -Leaf $ScriptDir) -ieq "templates" -and (
        (Test-Path -LiteralPath (Join-Path $ParentDir "START-ENGRAM-NDIV.bat")) -or
        (Test-Path -LiteralPath (Join-Path $ParentDir "src\build_ndiv_muvluv_aimod.py")) -or
        (Test-Path -LiteralPath (Join-Path $ParentDir "mods_shelf\ndiv_muvluv_ja.aimod\manifest.json"))
    )) {
    $PackRoot = $ParentDir
} else {
    $PackRoot = $ScriptDir
}

$HostAddr = "127.0.0.1"
$Port = 18088
$EngramDir = ""
$EngineSourceLabel = "auto-detected"
$NoGui = $false
$SelfCheck = $false
$NoAutostart = $false
$ExtraArgs = New-Object System.Collections.Generic.List[string]

for ($i = 0; $i -lt $args.Count; $i++) {
    $a = [string]$args[$i]
    switch -Regex ($a) {
        '^--engram-dir$' {
            if ($i + 1 -lt $args.Count) {
                $i++
                $EngramDir = [string]$args[$i]
                $EngineSourceLabel = "custom (--engram-dir)"
            }
        }
        '^--port$' {
            if ($i + 1 -lt $args.Count) {
                $i++
                $Port = [int]$args[$i]
            }
        }
        '^--host$' {
            if ($i + 1 -lt $args.Count) {
                $i++
                $HostAddr = [string]$args[$i]
            }
        }
        '^--no-gui$'       { $NoGui = $true }
        '^--self-check$'   { $SelfCheck = $true }
        '^--no-autostart$' { $NoAutostart = $true }
        default            { $ExtraArgs.Add($a) }
    }
}

$PackMod = Join-Path $PackRoot "mods_shelf\ndiv_muvluv_ja.aimod"
$PrefsFile = Join-Path $PackRoot "launcher_prefs.json"

function Mask-UserText([string]$Text) {
    if (-not $Text) { return "" }
    $out = $Text
    if ($env:USERPROFILE) {
        $out = [regex]::Replace($out, [regex]::Escape($env:USERPROFILE), "<USER>", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    }
    if ($env:USERNAME) {
        $out = [regex]::Replace($out, "(?<![A-Za-z0-9_])$([regex]::Escape($env:USERNAME))(?![A-Za-z0-9_])", "<USER>", [System.Text.RegularExpressions.RegexOptions]::IgnoreCase)
    }
    return $out
}

function Probe-PythonExe([string]$ExePath) {
    if (-not $ExePath) { return $null }
    $clean = $ExePath.Trim().Trim('"')
    if (-not (Test-Path -LiteralPath $clean)) { return $null }
    try {
        $out = (& $clean -c "import sys, struct; print('{}.{}.{}|{}'.format(sys.version_info[0], sys.version_info[1], sys.version_info[2], struct.calcsize('P')*8))" 2>$null | Select-Object -First 1)
        if ($out -match '^(\d+)\.(\d+)\.(\d+)\|(\d+)$') {
            return [pscustomobject]@{
                Path   = $clean
                Major  = [int]$Matches[1]
                Minor  = [int]$Matches[2]
                Micro  = [int]$Matches[3]
                Bits   = [int]$Matches[4]
                VerStr = "$($Matches[1]).$($Matches[2]).$($Matches[3])"
            }
        }
    } catch {}
    return $null
}

function Find-CompatiblePython {
    $seen = New-Object 'System.Collections.Generic.HashSet[string]' ([System.StringComparer]::OrdinalIgnoreCase)

    # 1. Standard py launcher tags (3.12 > 3.11 > 3.13)
    foreach ($tag in @("-3.12", "-3.11", "-3.13")) {
        try {
            $exe = (& py $tag -c "import sys; print(sys.executable)" 2>$null | Select-Object -First 1)
            if ($exe -and $seen.Add($exe.Trim())) {
                $info = Probe-PythonExe $exe
                if ($info -and $info.Major -eq 3 -and ($info.Minor -ge 11 -and $info.Minor -le 13)) {
                    return [pscustomobject]@{ Info = $info; Source = "py $tag" }
                }
            }
        } catch {}
    }

    # 2. Full `py -0p` scan (catches vendor PEP-514 tags like -V:Astral\CPython3.12.10)
    $py0pHits = @()
    try {
        $lines = & py -0p 2>$null
        foreach ($line in $lines) {
            if ($line -match '^\s*(?:-V:)?(\S+)(?:\s+\*)?\s+([A-Za-z]:\\.+?python(?:\d+(?:\.\d+)?)?\.exe)\s*$') {
                $tagName = $Matches[1].Trim()
                $exe = $Matches[2].Trim().Trim('"')
                if ($seen.Add($exe)) {
                    $info = Probe-PythonExe $exe
                    if ($info -and $info.Major -eq 3 -and ($info.Minor -ge 11 -and $info.Minor -le 13)) {
                        $mRank = if ($info.Minor -eq 12) { 0 } elseif ($info.Minor -eq 11) { 1 } else { 2 }
                        $aRank = if ($info.Bits -ge 64) { 0 } else { 1 }
                        $py0pHits += [pscustomobject]@{ ArchRank = $aRank; MinorRank = $mRank; NegMicro = -$info.Micro; Info = $info; Source = "py -0p ($tagName)" }
                    }
                }
            }
        }
    } catch {}
    if ($py0pHits.Count -gt 0) {
        $best = $py0pHits | Sort-Object ArchRank, MinorRank, NegMicro | Select-Object -First 1
        return [pscustomobject]@{ Info = $best.Info; Source = $best.Source }
    }

    # 3. `uv python find` & standard uv / PythonCore user directories
    $dirHits = @()
    try {
        $uvExe = (& uv python find ">=3.11,<3.14" 2>$null | Select-Object -First 1)
        if ($uvExe -and $seen.Add($uvExe.Trim())) {
            $info = Probe-PythonExe $uvExe
            if ($info -and $info.Major -eq 3 -and ($info.Minor -ge 11 -and $info.Minor -le 13)) {
                $mRank = if ($info.Minor -eq 12) { 0 } elseif ($info.Minor -eq 11) { 1 } else { 2 }
                $aRank = if ($info.Bits -ge 64) { 0 } else { 1 }
                $dirHits += [pscustomobject]@{ ArchRank = $aRank; MinorRank = $mRank; NegMicro = -$info.Micro; Info = $info; Source = "uv python find" }
            }
        }
    } catch {}

    $patterns = @()
    if ($env:APPDATA) { $patterns += (Join-Path $env:APPDATA "uv\python\cpython-3.1[123]*\python.exe") }
    if ($env:LOCALAPPDATA) { $patterns += (Join-Path $env:LOCALAPPDATA "Programs\Python\Python31[123]\python.exe") }
    foreach ($pat in $patterns) {
        foreach ($f in (Get-Item -Path $pat -ErrorAction SilentlyContinue)) {
            if ($seen.Add($f.FullName)) {
                $info = Probe-PythonExe $f.FullName
                if ($info -and $info.Major -eq 3 -and ($info.Minor -ge 11 -and $info.Minor -le 13)) {
                    $mRank = if ($info.Minor -eq 12) { 0 } elseif ($info.Minor -eq 11) { 1 } else { 2 }
                    $aRank = if ($info.Bits -ge 64) { 0 } else { 1 }
                    $dirHits += [pscustomobject]@{ ArchRank = $aRank; MinorRank = $mRank; NegMicro = -$info.Micro; Info = $info; Source = "user-python-dir" }
                }
            }
        }
    }
    if ($dirHits.Count -gt 0) {
        $best = $dirHits | Sort-Object ArchRank, MinorRank, NegMicro | Select-Object -First 1
        return [pscustomobject]@{ Info = $best.Info; Source = $best.Source }
    }

    # 4. Default `python` on PATH
    $pyCmd = Get-Command python -ErrorAction SilentlyContinue
    if ($pyCmd -and $pyCmd.Source -and $seen.Add($pyCmd.Source)) {
        $info = Probe-PythonExe $pyCmd.Source
        if ($info -and $info.Major -eq 3 -and ($info.Minor -ge 11 -and $info.Minor -le 13)) {
            return [pscustomobject]@{ Info = $info; Source = "PATH python" }
        }
    }
    return $null
}

function Get-DefaultPythonVersion {
    $pyCmd = Get-Command python -ErrorAction SilentlyContinue
    if ($pyCmd -and $pyCmd.Source) {
        $info = Probe-PythonExe $pyCmd.Source
        if ($info) { return $info.VerStr }
    }
    return ""
}

function Ensure-CompatiblePython {
    $defaultVer = Get-DefaultPythonVersion
    $found = Find-CompatiblePython
    if ($found) {
        if ($defaultVer -and ($defaultVer -match '^3\.(1[4-9]|[2-9]\d)')) {
            Write-Host "[案内] 既定の python は $defaultVer ですが、互換性のある Python $($found.Info.VerStr) [$($found.Source)] を自動検出したため、そちらを使用します。"
        } else {
            Write-Host "[確認] 互換 Python $($found.Info.VerStr) [$($found.Source)] を検出しました。"
        }
        return $found.Info.Path
    }

    Write-Host ""
    if ($defaultVer -and ($defaultVer -match '^3\.(1[4-9]|[2-9]\d)')) {
        Write-Host "[案内] 既定の python は $defaultVer ですが、OpenVINO 動作基盤は Python 3.11〜3.13 が必要です。"
        Write-Host "       既存の Python $defaultVer は上書きせず、Python 3.12 を並列導入できます。"
    } else {
        Write-Host "[案内] 互換性のある Python 3.11〜3.13 が見つかりませんでした。"
    }

    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if ($winget) {
        $ans = Read-Host "Windows 公式 winget で Python 3.12 を並列インストールしますか？ [Y/n]"
        if (-not $ans -or $ans.Trim().ToUpper() -ne "N") {
            & winget install -e --id Python.Python.3.12 --scope user --accept-package-agreements --accept-source-agreements
            $foundAfter = Find-CompatiblePython
            if ($foundAfter) {
                return $foundAfter.Info.Path
            }
            Write-Host "[案内] Python 3.12 の導入が完了しました。PATH 反映のため一度ウィンドウを閉じて、"
            Write-Host "       もう一度 START-ENGRAM-NDIV.bat をダブルクリックしてください。"
            exit 1
        }
    }
    Write-Host "[お願い] https://www.python.org/downloads/ から Python 3.12 (Add Python to PATH にチェック) を"
    Write-Host "         インストールしてから再度 START-ENGRAM-NDIV.bat を実行してください。"
    exit 1
}

function Download-EngramEngine {
    $engParent = Join-Path $PackRoot "engine"
    if (-not (Test-Path -LiteralPath $engParent)) {
        New-Item -ItemType Directory -Path $engParent | Out-Null
    }
    $tarPath = Join-Path $engParent "engram_release.tar.gz"
    Write-Host "[1/2] engram-kernel-ai ($REQUIRED_ENGRAM_TAG) をダウンロードしています..."
    & curl.exe -fL $ENGRAM_ARCHIVE_URL -o $tarPath
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[エラー] ダウンロードに失敗しました。インターネット接続を確認してください。"
        Write-Host "         URL: $ENGRAM_ARCHIVE_URL"
        return $null
    }
    Write-Host "[2/2] アーカイブを展開しています..."
    & tar.exe -xzf $tarPath -C $engParent
    if ($LASTEXITCODE -ne 0) {
        Write-Host "[エラー] アーカイブの展開に失敗しました。"
        return $null
    }
    Remove-Item -LiteralPath $tarPath -Force -ErrorAction SilentlyContinue

    $expectedDir = Join-Path $engParent ("engram-kernel-ai-" + $REQUIRED_ENGRAM_TAG.TrimStart("v"))
    if (Test-Path -LiteralPath (Join-Path $expectedDir "poc\ek_cli.py")) {
        return $expectedDir
    }
    $dirs = Get-ChildItem -LiteralPath $engParent -Directory -Filter "engram-kernel-ai*" -ErrorAction SilentlyContinue | Sort-Object Name -Descending
    foreach ($d in $dirs) {
        if (Test-Path -LiteralPath (Join-Path $d.FullName "poc\poc_a_router\game_launcher_gui.py")) {
            return $d.FullName
        }
    }
    foreach ($d in $dirs) {
        if (Test-Path -LiteralPath (Join-Path $d.FullName "poc\ek_cli.py")) {
            return $d.FullName
        }
    }
    return $null
}

function Format-WindowsArgString([string[]]$ArgArray) {
    $parts = New-Object System.Collections.Generic.List[string]
    foreach ($raw in $ArgArray) {
        $s = [string]$raw
        if ($s.Length -eq 0) {
            $parts.Add('""')
        } elseif ($s -match '[\s"]') {
            $escaped = ($s -replace '(\\*)"', '$1$1\"') -replace '(\\+)$', '$1$1'
            $parts.Add('"' + $escaped + '"')
        } else {
            $parts.Add($s)
        }
    }
    return ($parts -join " ")
}

function Test-EngineSupportsTorchFreeRuntime([string]$Dir) {
    if (-not $Dir) { return $false }
    $sockInit = Join-Path $Dir "poc\poc_b_socket\__init__.py"
    $studioPy = Join-Path $Dir "poc\poc_a_router\studio_service.py"
    $guiPy    = Join-Path $Dir "poc\poc_a_router\game_launcher_gui.py"
    $halPy    = Join-Path $Dir "poc\poc_a_router\hal_core_adapter.py"
    if (-not (Test-Path -LiteralPath $sockInit)) { return $false }
    $sockTxt = Get-Content -LiteralPath $sockInit -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if (-not $sockTxt -or $sockTxt -notmatch "def __getattr__") { return $false }
    if (Test-Path -LiteralPath $studioPy) {
        $studioTxt = Get-Content -LiteralPath $studioPy -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
        if ($studioTxt -and $studioTxt -match "poc_b_socket\.run_stage3_sidecar_and_cvec") { return $false }
    }
    if (Test-Path -LiteralPath $guiPy) {
        $guiTxt = Get-Content -LiteralPath $guiPy -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
        if (-not $guiTxt -or $guiTxt -notmatch "def _bring_to_front") { return $false }
    }
    $rpPy     = Join-Path $Dir "poc\poc_a_router\roleplay_engine.py"
    if (Test-Path -LiteralPath $halPy) {
        $halTxt = Get-Content -LiteralPath $halPy -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
        if (-not $halTxt -or $halTxt -notmatch "_render_qwen3_chatml_fallback") { return $false }
    }
    if (Test-Path -LiteralPath $rpPy) {
        $rpTxt = Get-Content -LiteralPath $rpPy -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
        if (-not $rpTxt -or $rpTxt -notmatch "register_drift:feminine_on_male") { return $false }
    }
    $daemonPy = Join-Path $Dir "poc\poc_a_router\ek_daemon.py"
    if (Test-Path -LiteralPath $daemonPy) {
        $daemonTxt = Get-Content -LiteralPath $daemonPy -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
        if (-not $daemonTxt -or $daemonTxt -notmatch "_resolve_roleplay_mod_lora_spec_locked" -or $daemonTxt -notmatch "startup_nonce") { return $false }
    }
    $dbPy = Join-Path $Dir "poc\poc_a_router\dialogue_bank.py"
    $ubPy = Join-Path $Dir "poc\poc_a_router\utterance_bridge.py"
    if (-not (Test-Path -LiteralPath $dbPy) -or -not (Test-Path -LiteralPath $ubPy)) { return $false }
    $dbTxt = Get-Content -LiteralPath $dbPy -Raw -Encoding UTF8 -ErrorAction SilentlyContinue
    if (-not $dbTxt -or $dbTxt -notmatch "domain_focus") { return $false }
    $abiPy = Join-Path $Dir "poc\poc_a_router\abi_v1_contract.py"
    if (-not (Test-Path -LiteralPath $abiPy)) { return $false }
    return $true
}

# --- Step 1: Locate engram-kernel-ai ---
if (-not $EngramDir) {
    $reqEngineFolder = "engram-kernel-ai-" + $REQUIRED_ENGRAM_TAG.TrimStart("v")
    $probeList = @(
        @{ Path = (Join-Path $PackRoot ("engine\" + $reqEngineFolder)); Label = ".\engine\$reqEngineFolder" },
        @{ Path = (Join-Path $PackRoot "engine\engram-kernel-ai");      Label = ".\engine\engram-kernel-ai" }
    )
    $engParent = Join-Path $PackRoot "engine"
    if (Test-Path -LiteralPath $engParent) {
        $subDirs = Get-ChildItem -LiteralPath $engParent -Directory -Filter "engram-kernel-ai*" -ErrorAction SilentlyContinue | Sort-Object Name -Descending
        foreach ($d in $subDirs) {
            if ((Test-Path -LiteralPath (Join-Path $d.FullName "poc\poc_a_router\game_launcher_gui.py")) -and (Test-EngineSupportsTorchFreeRuntime $d.FullName)) {
                $probeList += @{ Path = $d.FullName; Label = ".\engine\$($d.Name)" }
            }
        }
        foreach ($d in $subDirs) {
            if (Test-Path -LiteralPath (Join-Path $d.FullName "poc\poc_a_router\game_launcher_gui.py")) {
                $probeList += @{ Path = $d.FullName; Label = ".\engine\$($d.Name)" }
            }
        }
        foreach ($d in $subDirs) {
            $probeList += @{ Path = $d.FullName; Label = ".\engine\$($d.Name)" }
        }
    }
    $probeList += @(
        @{ Path = (Join-Path $PackRoot "engram-kernel-ai");        Label = ".\engram-kernel-ai" },
        @{ Path = (Join-Path $PackRoot "..\engram-kernel-ai");     Label = "..\engram-kernel-ai" },
        @{ Path = (Join-Path $PackRoot "..\..\engram-kernel-ai");  Label = "..\..\engram-kernel-ai" }
    )
    if ($env:ENGRAM_KERNEL_DIR) {
        $probeList += @{ Path = $env:ENGRAM_KERNEL_DIR; Label = "env:ENGRAM_KERNEL_DIR" }
    }
    if ($env:USERPROFILE) {
        $probeList += @{ Path = (Join-Path $env:USERPROFILE "hermes_workspace\engram-kernel-ai"); Label = "local-workspace (masked)" }
        $probeList += @{ Path = (Join-Path $env:USERPROFILE "engram-kernel-ai");                  Label = "user-home (masked)" }
    }
    foreach ($item in $probeList) {
        if (Test-Path -LiteralPath (Join-Path $item.Path "poc\ek_cli.py")) {
            $EngramDir = (Resolve-Path -LiteralPath $item.Path).Path
            $EngineSourceLabel = $item.Label
            break
        }
    }
}

if (-not $EngramDir) {
    Write-Host "============================================================================"
    Write-Host " [初回セットアップ] 動作基盤 engram-kernel-ai ($REQUIRED_ENGRAM_TAG) が見つかりません"
    Write-Host "============================================================================"
    Write-Host " GitHub 公式リリースからこのフォルダ内の .\engine\ へ自動ダウンロードして"
    Write-Host " 初期セットアップを実行できます（Git 不要・ゲーム本体フォルダは一切変更しません）。"
    Write-Host ""
    $ans = Read-Host "自動ダウンロードを開始しますか？ [Y/n]"
    if ($ans -and $ans.Trim().ToUpper() -eq "N") {
        $manual = Read-Host "既存の engram-kernel-ai フォルダがある場合はパスを入力してください"
        $EngramDir = $manual.Trim().Trim('"')
        $EngineSourceLabel = "manual-input (masked)"
    } else {
        $dl = Download-EngramEngine
        if (-not $dl) { exit 1 }
        $EngramDir = $dl
        $EngineSourceLabel = ".\engine\$(Split-Path -Leaf $dl)"
    }
}

if (-not $EngramDir -or -not (Test-Path -LiteralPath (Join-Path $EngramDir "poc\ek_cli.py"))) {
    Write-Host "[エラー] engram-kernel-ai フォルダ（poc\ek_cli.py）を特定できませんでした。"
    exit 1
}

# Offer 1-key upgrade if an older v0.10.0/v0.10.1 engine lacks GUI launcher or torch-free lazy imports
$GuiScript = Join-Path $EngramDir "poc\poc_a_router\game_launcher_gui.py"
$HasGui = Test-Path -LiteralPath $GuiScript
$HasTorchFree = Test-EngineSupportsTorchFreeRuntime $EngramDir
if ((-not $NoGui -and -not $HasGui) -or (-not $HasTorchFree)) {
    Write-Host "============================================================================"
    Write-Host " [アップデート案内] 修正版 engram-kernel-ai ($REQUIRED_ENGRAM_TAG) へ更新できます"
    Write-Host "============================================================================"
    if (-not $HasGui) {
        Write-Host " 現在検出されたエンジン ($EngineSourceLabel) は旧バージョンのため、"
        Write-Host " ネイティブ GUI ランチャー（NPU/GPU/CPU 手動切替・速度テスト・1クリックコピー）が含まれていません。"
    } else {
        Write-Host " 現在検出されたエンジン ($EngineSourceLabel) は旧版のため、"
        Write-Host " Tier-M 4B切替・日本語L2検索強化・ハイブリッド対話バンク対応版（$REQUIRED_ENGRAM_TAG）へ更新できます。"
    }
    Write-Host " ※ 既存の軽量モデル重みキャッシュ（約 1.5 GB）は自動で引き継がれます。"
    Write-Host ""
    $upg = Read-Host ".\engine\ へ $REQUIRED_ENGRAM_TAG を自動アップデートしますか？ [Y/n]"
    if (-not $upg -or $upg.Trim().ToUpper() -ne "N") {
        $prevDir = $EngramDir
        $newDir = Download-EngramEngine
        if ($newDir) {
            $oldCache = Join-Path $prevDir "poc\.cache\ov_models"
            $newCache = Join-Path $newDir "poc\.cache\ov_models"
            if ((Test-Path -LiteralPath $oldCache) -and -not (Test-Path -LiteralPath $newCache)) {
                Write-Host "[引き継ぎ] 既存のモデル重みキャッシュを引き継いでいます..."
                New-Item -ItemType Directory -Path (Split-Path -Parent $newCache) -Force | Out-Null
                Copy-Item -LiteralPath $oldCache -Destination $newCache -Recurse -Force
            }
            $EngramDir = $newDir
            $EngineSourceLabel = ".\engine\$(Split-Path -Leaf $newDir)"
            $GuiScript = Join-Path $EngramDir "poc\poc_a_router\game_launcher_gui.py"
        } elseif (-not $HasGui) {
            Write-Host "[案内] 更新をスキップし、従来のコンソールモードで起動します。"
            $NoGui = $true
        }
    } elseif (-not $HasGui) {
        Write-Host "[案内] 従来のコンソールモードで起動します。"
        $NoGui = $true
    }
}

# --- Step 2: Ensure poc\.venv & OpenVINO model ---
$VenvPy  = Join-Path $EngramDir "poc\.venv\Scripts\python.exe"
$VenvPyw = Join-Path $EngramDir "poc\.venv\Scripts\pythonw.exe"

if (-not (Test-Path -LiteralPath $VenvPy)) {
    Write-Host ""
    Write-Host "[初回構築] Python 仮想環境と軽量 AI コアモデルを準備します（初回のみ数分かかります）..."
    $CompatPy = Ensure-CompatiblePython
    Push-Location -LiteralPath $EngramDir
    try {
        & cmd.exe /c "`"$(Join-Path $EngramDir 'SETUP-ENGRAM.bat')`" --python `"$CompatPy`" --skip-warmup --non-interactive"
        $setupRc = $LASTEXITCODE
    } finally {
        Pop-Location
    }
    if ($setupRc -ne 0 -or -not (Test-Path -LiteralPath $VenvPy)) {
        Write-Host "[エラー] SETUP-ENGRAM.bat の初期構築が中断されました（終了コード: $setupRc）。"
        exit 1
    }
}

$ModelBal = Join-Path $EngramDir "poc\.cache\ov_models\qwen3-1.7b-52k-triage-v2-int4-ov\openvino_model.xml"
if (-not (Test-Path -LiteralPath $ModelBal)) {
    Write-Host "[初回モデル取得] OpenVINO INT4 軽量モデルをダウンロードしています..."
    Push-Location -LiteralPath $EngramDir
    try {
        & $VenvPy "poc\scripts\bootstrap_models.py" --download --profile balanced
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[エラー] モデル重みの取得に失敗しました。ネットワーク接続を確認して再実行してください。"
            exit 1
        }
    } finally {
        Pop-Location
    }
}

# --- Step 3: Auto-Heal Missing .aimod (supports GitHub Code -> Download ZIP source archive!) ---
$PackManifest = Join-Path $PackMod "manifest.json"
if (-not (Test-Path -LiteralPath $PackManifest)) {
    $BuildMod = Join-Path $PackRoot "build\ndiv_muvluv_ja.aimod"
    $BuilderPy = Join-Path $PackRoot "src\build_ndiv_muvluv_aimod.py"

    if (Test-Path -LiteralPath (Join-Path $BuildMod "manifest.json")) {
        New-Item -ItemType Directory -Path (Split-Path -Parent $PackMod) -Force | Out-Null
        Copy-Item -LiteralPath $BuildMod -Destination $PackMod -Recurse -Force
    } elseif (Test-Path -LiteralPath $BuilderPy) {
        Write-Host "[自動補完] ソースZIP構成を検出しました。ndiv_muvluv_ja.aimod を自動コンパイルしています（< 1秒）..."
        & $VenvPy $BuilderPy --engram-root $EngramDir --out-dir $PackMod
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $PackManifest)) {
            Write-Host "[エラー] ndiv_muvluv_ja.aimod の自動生成に失敗しました。"
            exit 1
        }
    } else {
        Write-Host "[案内] .\mods_shelf\ndiv_muvluv_ja.aimod が見つかりません。"
        $dlPack = Read-Host "GitHub Releases から配布パック ($PACK_VER) を自動取得して補完しますか？ [Y/n]"
        if (-not $dlPack -or $dlPack.Trim().ToUpper() -ne "N") {
            $tmpZip = Join-Path $PackRoot "ndiv_pack_release.zip"
            $tmpDir = Join-Path $PackRoot "_tmp_pack_extract"
            & curl.exe -fL $PACK_RELEASE_ZIP_URL -o $tmpZip
            if ($LASTEXITCODE -ne 0) {
                Write-Host "[エラー] 配布パックのダウンロードに失敗しました。"
                exit 1
            }
            if (Test-Path -LiteralPath $tmpDir) { Remove-Item -LiteralPath $tmpDir -Recurse -Force }
            Expand-Archive -LiteralPath $tmpZip -DestinationPath $tmpDir -Force
            $srcShelf = Join-Path $tmpDir "mods_shelf\ndiv_muvluv_ja.aimod"
            if (Test-Path -LiteralPath (Join-Path $srcShelf "manifest.json")) {
                New-Item -ItemType Directory -Path (Split-Path -Parent $PackMod) -Force | Out-Null
                Copy-Item -LiteralPath $srcShelf -Destination $PackMod -Recurse -Force
            }
            Remove-Item -LiteralPath $tmpZip -Force -ErrorAction SilentlyContinue
            Remove-Item -LiteralPath $tmpDir -Recurse -Force -ErrorAction SilentlyContinue
        }
    }
}

if (-not (Test-Path -LiteralPath $PackManifest)) {
    Write-Host "[エラー] .\mods_shelf\ndiv_muvluv_ja.aimod が見つかりません。Releases の ZIP を展開してから実行してください。"
    exit 1
}

# --- Step 4: Launch Stage-29 Native GUI (zero console) or Classic Console ---
$ModsShelfDir = Join-Path $PackRoot "mods_shelf"
$EngramShelfDir = Join-Path $EngramDir "runtime\mods_shelf"

if ($SelfCheck) {
    Push-Location -LiteralPath $EngramDir
    try {
        $cliArgs = @(
            "poc\ek_cli.py", "game-gui",
            "--host", $HostAddr,
            "--port", "$Port",
            "--mod", $PackMod,
            "--mod-shelf", $ModsShelfDir,
            "--prefs-file", $PrefsFile,
            "--self-check"
        )
        & $VenvPy @cliArgs
        exit $LASTEXITCODE
    } finally {
        Pop-Location
    }
}

if (-not $NoGui -and (Test-Path -LiteralPath $GuiScript)) {
    $LaunchPy = if (Test-Path -LiteralPath $VenvPyw) { $VenvPyw } else { $VenvPy }
    $guiArgs = @(
        "poc\ek_cli.py", "game-gui",
        "--host", $HostAddr,
        "--port", "$Port",
        "--mod", $PackMod,
        "--mod-shelf", $ModsShelfDir,
        "--mod-shelf", $EngramShelfDir,
        "--prefs-file", $PrefsFile
    )
    if ($NoAutostart) { $guiArgs += "--no-autostart" }
    foreach ($ex in $ExtraArgs) { $guiArgs += $ex }

    $argLine = Format-WindowsArgString $guiArgs
    Write-Host ""
    Write-Host "[起動中] NDIV 専用 GUI ランチャーを起動しています..."
    Write-Host "         （ウィンドウが表示されるまで 5〜10 秒ほどかかる場合があります）"

    $crashLog = Join-Path $PackRoot "launcher_crash.log"
    if (Test-Path -LiteralPath $crashLog) {
        Remove-Item -LiteralPath $crashLog -Force -ErrorAction SilentlyContinue
    }

    $guiProc = Start-Process -FilePath $LaunchPy -WorkingDirectory $EngramDir -ArgumentList $argLine -PassThru

    $exitedEarly = $false
    for ($w = 0; $w -lt 12; $w++) {
        Start-Sleep -Milliseconds 200
        if ($guiProc.HasExited) {
            $exitedEarly = $true
            break
        }
    }

    if (-not $exitedEarly) {
        exit 0
    }

    $guiRc = $guiProc.ExitCode
    if ($guiRc -eq 0) {
        exit 0
    }

    Write-Host ""
    Write-Host "[警告] GUI ランチャーが起動直後に終了しました（終了コード: $guiRc）。"
    if (Test-Path -LiteralPath $crashLog) {
        Write-Host "--- launcher_crash.log ---"
        Get-Content -LiteralPath $crashLog -Encoding UTF8 | Select-Object -Last 25 | ForEach-Object { Write-Host $_ }
        Write-Host "--------------------------"
    }
    if ($LaunchPy -ieq $VenvPyw -and (Test-Path -LiteralPath $VenvPy)) {
        Write-Host "[再試行] python.exe 経由で GUI ランチャーを起動します..."
        Push-Location -LiteralPath $EngramDir
        try {
            & $VenvPy @guiArgs
            if ($LASTEXITCODE -eq 0) { exit 0 }
        } finally {
            Pop-Location
        }
    }
    Write-Host "[フォールバック] コンソールモードでサーバーを起動します..."
}

Write-Host ""
Write-Host "============================================================================"
Write-Host " Never Die in Vain (NDIV) 日本語AI衛士会話サーバー [$PACK_VER コンソールモード]"
Write-Host "============================================================================"
Write-Host " エンジン参照先   : $EngineSourceLabel (プライバシー保護のためユーザー名非表示)"
Write-Host " 搭載カートリッジ : .\mods_shelf\ndiv_muvluv_ja.aimod (純粋データ 244チャンク + 3,986件対話バンク + 男女口調定義)"
Write-Host " ゲーム共存モード : --game-safe (NPU -> Intel GPU -> CPU 28L 4-6T BelowNormal 自動選択)"
Write-Host "----------------------------------------------------------------------------"
Write-Host " 【NDIV ゲーム内の接続設定（初回のみ入力してください）】"
Write-Host "   1. 設定 > AIチャット > サービス : その他"
Write-Host "   2. アドレス                     : http://${HostAddr}:${Port}/v1"
Write-Host "   3. キー                         : engram-local  (空欄でも動作します)"
Write-Host "   4. モデル                       : ndiv_muvluv_ja (「モデル検索」からも選択可)"
Write-Host "   5. 「テスト」を押して READY 表示を確認 > 「保存」"
Write-Host "============================================================================"
Write-Host ""

Push-Location -LiteralPath $EngramDir
try {
    $srvArgs = @(
        "poc\ek_cli.py", "serve", "--game-safe",
        "--host", $HostAddr,
        "--port", "$Port",
        "--mod", $PackMod,
        "--mod-shelf", $ModsShelfDir,
        "--mod-shelf", $EngramShelfDir,
        "--profile", "gaming"
    )
    foreach ($ex in $ExtraArgs) { $srvArgs += $ex }
    & $VenvPy @srvArgs
    $exitCode = $LASTEXITCODE
} finally {
    Pop-Location
}

if ($exitCode -ne 0) {
    Write-Host ""
    Write-Host "[停止] サーバーが終了しました（コード: $exitCode）。"
    Write-Host "[ヒント] ポート $Port が使用中の場合は START-ENGRAM-NDIV.bat --port 18089 を試し、"
    Write-Host "         ゲーム側のアドレスを http://127.0.0.1:18089/v1 に変更してください。"
}
exit $exitCode
