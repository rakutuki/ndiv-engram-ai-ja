@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

cd /d "%~dp0"

set "PACK_VER=v0.1.0-beta.1"
set "REQUIRED_ENGRAM_TAG=v0.10.0"
set "ENGRAM_ARCHIVE_URL=https://github.com/rakutuki/engram-kernel-ai/archive/refs/tags/%REQUIRED_ENGRAM_TAG%.tar.gz"
set "PORT=18080"
set "HOST=127.0.0.1"
set "PACK_MOD=%~dp0mods_shelf\ndiv_muvluv_ja.aimod"
set "ENGRAM_DIR="
set "ENGINE_SOURCE_LABEL=auto-detected"
set "EXTRA_ARGS="

:parse_args
if "%~1"=="" goto find_engram
if /I "%~1"=="--engram-dir" (
    set "ENGRAM_DIR=%~2"
    set "ENGINE_SOURCE_LABEL=custom (--engram-dir)"
    shift
    shift
    goto parse_args
)
if /I "%~1"=="--port" (
    set "PORT=%~2"
    shift
    shift
    goto parse_args
)
set "EXTRA_ARGS=!EXTRA_ARGS! %1"
shift
goto parse_args

:find_engram
if not "%ENGRAM_DIR%"=="" goto check_engram
if exist "%~dp0engine\engram-kernel-ai\poc\ek_cli.py" (
    set "ENGRAM_DIR=%~dp0engine\engram-kernel-ai"
    set "ENGINE_SOURCE_LABEL=.\engine\engram-kernel-ai"
)
if "%ENGRAM_DIR%"=="" if exist "%~dp0engine\engram-kernel-ai-0.10.0\poc\ek_cli.py" (
    set "ENGRAM_DIR=%~dp0engine\engram-kernel-ai-0.10.0"
    set "ENGINE_SOURCE_LABEL=.\engine\engram-kernel-ai-0.10.0"
)
if "%ENGRAM_DIR%"=="" if exist "%~dp0engram-kernel-ai\poc\ek_cli.py" (
    set "ENGRAM_DIR=%~dp0engram-kernel-ai"
    set "ENGINE_SOURCE_LABEL=.\engram-kernel-ai"
)
if "%ENGRAM_DIR%"=="" if exist "%~dp0..\engram-kernel-ai\poc\ek_cli.py" (
    set "ENGRAM_DIR=%~dp0..\engram-kernel-ai"
    set "ENGINE_SOURCE_LABEL=..\engram-kernel-ai"
)
if "%ENGRAM_DIR%"=="" if exist "%~dp0..\..\engram-kernel-ai\poc\ek_cli.py" (
    set "ENGRAM_DIR=%~dp0..\..\engram-kernel-ai"
    set "ENGINE_SOURCE_LABEL=..\..\engram-kernel-ai"
)
if "%ENGRAM_DIR%"=="" if defined ENGRAM_KERNEL_DIR if exist "%ENGRAM_KERNEL_DIR%\poc\ek_cli.py" (
    set "ENGRAM_DIR=%ENGRAM_KERNEL_DIR%"
    set "ENGINE_SOURCE_LABEL=env:ENGRAM_KERNEL_DIR"
)
if "%ENGRAM_DIR%"=="" if exist "%USERPROFILE%\hermes_workspace\engram-kernel-ai\poc\ek_cli.py" (
    set "ENGRAM_DIR=%USERPROFILE%\hermes_workspace\engram-kernel-ai"
    set "ENGINE_SOURCE_LABEL=local-workspace (masked)"
)
if "%ENGRAM_DIR%"=="" if exist "%USERPROFILE%\engram-kernel-ai\poc\ek_cli.py" (
    set "ENGRAM_DIR=%USERPROFILE%\engram-kernel-ai"
    set "ENGINE_SOURCE_LABEL=user-home (masked)"
)

if not "%ENGRAM_DIR%"=="" goto check_engram

echo ============================================================================
echo  [初回セットアップ] 動作基盤 engram-kernel-ai (%REQUIRED_ENGRAM_TAG%) が見つかりません
echo ============================================================================
echo  GitHub 公式リリースからこのフォルダ内の .\engine\ へ自動ダウンロードして
echo  初期セットアップを実行できます（Git 不要・ゲーム本体フォルダは一切変更しません）。
echo.
set "DL_CHOICE=Y"
set /p "DL_CHOICE=自動ダウンロードを開始しますか？ [Y/n]: "
if /I "!DL_CHOICE!"=="N" (
    echo.
    set /p "ENGRAM_DIR=既存の engram-kernel-ai フォルダがある場合はパスを入力してください: "
    set "ENGINE_SOURCE_LABEL=manual-input (masked)"
    goto check_engram
)

if not exist "%~dp0engine" mkdir "%~dp0engine"
echo [1/2] engram-kernel-ai (%REQUIRED_ENGRAM_TAG%) をダウンロードしています...
curl.exe -fL "%ENGRAM_ARCHIVE_URL%" -o "%~dp0engine\engram_release.tar.gz"
if errorlevel 1 (
    echo [エラー] ダウンロードに失敗しました。インターネット接続または公開リリース状態を確認してください。
    echo          URL: %ENGRAM_ARCHIVE_URL%
    pause
    exit /b 1
)

echo [2/2] アーカイブを展開しています...
tar.exe -xzf "%~dp0engine\engram_release.tar.gz" -C "%~dp0engine"
if errorlevel 1 (
    echo [エラー] アーカイブの展開に失敗しました。
    pause
    exit /b 1
)
del /q "%~dp0engine\engram_release.tar.gz" >nul 2>&1

for /d %%D in ("%~dp0engine\engram-kernel-ai*") do (
    if exist "%%~fD\poc\ek_cli.py" (
        set "ENGRAM_DIR=%%~fD"
        set "ENGINE_SOURCE_LABEL=.\engine\%%~nxD"
    )
)

:check_engram
if "%ENGRAM_DIR%"=="" (
    echo [エラー] engram-kernel-ai フォルダを特定できませんでした。
    pause
    exit /b 1
)
if not exist "%ENGRAM_DIR%\poc\ek_cli.py" (
    echo [エラー] 指定されたフォルダ内に poc\ek_cli.py が見つかりません。
    pause
    exit /b 1
)

if not exist "%PACK_MOD%\manifest.json" (
    echo [エラー] .\mods_shelf\ndiv_muvluv_ja.aimod が見つかりません。ZIP をすべて展開してから実行してください。
    pause
    exit /b 1
)

set "PY_EXE=%ENGRAM_DIR%\poc\.venv\Scripts\python.exe"
if not exist "%PY_EXE%" (
    echo.
    echo [初回構築] Python 仮想環境と軽量 AI コアモデルを準備します（初回のみ数分かかります）...
    call :ensure_system_python
    if errorlevel 1 (
        pause
        exit /b 1
    )
    pushd "%ENGRAM_DIR%"
    call SETUP-ENGRAM.bat --skip-warmup
    set "SETUP_RC=!ERRORLEVEL!"
    popd
    if not "!SETUP_RC!"=="0" (
        echo [エラー] SETUP-ENGRAM.bat の初期構築が中断されました（終了コード: !SETUP_RC!）。
        pause
        exit /b 1
    )
)

set "MODEL_BAL=%ENGRAM_DIR%\poc\.cache\ov_models\qwen3-1.7b-52k-triage-v2-int4-ov\openvino_model.xml"
if not exist "%MODEL_BAL%" (
    echo [初回モデル取得] OpenVINO INT4 軽量モデルをダウンロードしています...
    pushd "%ENGRAM_DIR%"
    "%PY_EXE%" "poc\scripts\bootstrap_models.py" --download --profile balanced
    set "BM_RC=!ERRORLEVEL!"
    popd
    if not "!BM_RC!"=="0" (
        echo [エラー] モデル重みの取得に失敗しました。ネットワーク接続を確認して再実行してください。
        pause
        exit /b 1
    )
)

echo.
echo ============================================================================
echo  Never Die in Vain (NDIV) 日本語AI衛士会話サーバー [%PACK_VER% 暫定テスト版]
echo ============================================================================
echo  エンジン参照先   : !ENGINE_SOURCE_LABEL! (プライバシー保護のためユーザー名非表示)
echo  搭載カートリッジ : .\mods_shelf\ndiv_muvluv_ja.aimod (純粋データ 90チャンク + 男女口調定義)
echo  ゲーム共存モード : --game-safe (NPU -^> Intel GPU -^> CPU 28L 4-6T BelowNormal 自動選択)
echo ----------------------------------------------------------------------------
echo  【NDIV ゲーム内の接続設定（初回のみ入力してください）】
echo    1. 設定 ^> AIチャット ^> サービス : その他
echo    2. アドレス                     : http://%HOST%:%PORT%/v1
echo    3. キー                         : engram-local  (空欄でも動作します)
echo    4. モデル                       : ndiv_muvluv_ja (「モデル検索」からも選択可)
echo    5. 「テスト」を押して READY 表示を確認 ^> 「保存」
echo ----------------------------------------------------------------------------
echo  ※ ゲームプレイ中はこの黒いウィンドウを閉じずにそのままにしておいてください。
echo  ※ スクリーンショットを共有しても Windows のユーザー名は表示されない設計です。
echo ============================================================================
echo.

pushd "%ENGRAM_DIR%"
"%PY_EXE%" poc\ek_cli.py serve --game-safe --host %HOST% --port %PORT% --mod "%PACK_MOD%" --mod-shelf "%~dp0mods_shelf" --mod-shelf runtime\mods_shelf --profile gaming %EXTRA_ARGS%
set "EXIT_CODE=%ERRORLEVEL%"
popd

if not "%EXIT_CODE%"=="0" (
    echo.
    echo [停止] サーバーが終了しました（コード: %EXIT_CODE%）。
    echo [ヒント] ポート %PORT% が使用中の場合は START-ENGRAM-NDIV.bat --port 18085 を試し、
    echo          ゲーム側のアドレスを http://127.0.0.1:18085/v1 に変更してください。
    pause
)
exit /b %EXIT_CODE%

:ensure_system_python
py -3.13 -c "import sys" >nul 2>&1 && exit /b 0
py -3.12 -c "import sys" >nul 2>&1 && exit /b 0
py -3.11 -c "import sys" >nul 2>&1 && exit /b 0
for /f "tokens=2 delims=." %%V in ('python -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')" 2^>nul') do (
    if "%%V"=="11" exit /b 0
    if "%%V"=="12" exit /b 0
    if "%%V"=="13" exit /b 0
)
echo [案内] Python 3.11〜3.13 が PC に見つかりません。
where winget >nul 2>&1
if not errorlevel 1 (
    set "PY_INSTALL=Y"
    set /p "PY_INSTALL=Windows 公式 winget で Python 3.12 を自動インストールしますか？ [Y/n]: "
    if /I not "!PY_INSTALL!"=="N" (
        winget install -e --id Python.Python.3.12 --scope user --accept-package-agreements --accept-source-agreements
        py -3.12 -c "import sys" >nul 2>&1 && exit /b 0
        echo [案内] Python 3.12 の導入が完了しました。PATH 反映のため一度このウィンドウを閉じて、
        echo        もう一度 START-ENGRAM-NDIV.bat をダブルクリックしてください。
        exit /b 1
    )
)
echo [お願い] https://www.python.org/downloads/ から Python 3.12 (Add Python to PATH にチェック) を
echo          インストールしてから再度 START-ENGRAM-NDIV.bat を実行してください。
exit /b 1
