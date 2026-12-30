# Never Die in Vain (NDIV) 軽量ローカル日本語 AI 衛士会話パック (`ndiv_muvluv_ja.aimod`)

> [!TIP]
> **導入用ファイルは右側の [Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases) から `NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.7.zip` をダウンロードしてください。**  
> （誤って緑の `<> Code -> Download ZIP` からソース一式を落とした場合でも、直下の `START-ENGRAM-NDIV.bat` が `.aimod` を自動補完してそのまま起動できます）

> **ステータス：`v0.1.0-beta.7` 暫定テスト版（Public Beta / Pre-release）**  
> ゲーム本体ファイル無改変・Ollama 不要・黒いコンソール画面なし（専用ネイティブ GUI ランチャー）・VRAM 0 MB（NPU / CPU 省負荷動作）

戦術機アクションファンゲーム **『Never Die in Vain (NDIV)』**（© 2026 Cigar-Frog Games）に標準搭載されている AI パイロット会話機能を、重いローカル LLM（Ollama 等）を使わずにマイクロカーネル型軽量 AI 基盤 **[`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai)**（約 `1.1 GB` RAM 常駐）で軽快に日本語化・ロールプレイ強化するための **純粋データ `.aimod` カートリッジ＆専用 GUI ランチャーキット** です。

非公式日本語化パッチ **[`never-die-in-vain-jp-patch`](https://github.com/rakutuki/never-die-in-vain-jp-patch)**（`user-dropbox/ja.po`）の訳語（戦術機名・BETA 種別・XINBA 技術ツリー兵装・因果律異常 GIDS 等）と 100% 表記を統一しています。

*Unofficial, pure-data Japanese worldbuilding & NPC persona `.aimod` cartridge for Never Die in Vain (NDIV)'s built-in "Other (OpenAI-compatible)" AI chat setting, powered by [`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai) (`~1.1 GB` RAM, `0 MB` VRAM on NPU / thread-capped CPU) with a beginner-friendly native GUI launcher. Zero game files modified or included.*

---

## `v0.1.0-beta.7` の主な機能・修正（生成パイロット口調自動推定＆ト書き・英単語除去）

- **ランダム生成パイロットの口調崩壊・ト書き混入・英単語混入を大幅改善（`engram-kernel-ai v0.10.6` 対応）**
  - 名簿外のランダム生成衛士でも、ゲームの開幕セリフ（例：「お前」「見てろよ」等）から性別・気質・タメ口レジスタを自動推定し、熱血ライバルが急に敬語や女性語尾へ崩れる現象を防止しました。
  - 括弧なしト書き（`少し寂しそうに言う。` 等）や英単語 1 語混入（`war` 等）の自動除去・再生成ガード、話題連動ローレ注入も追加しています。

- **同一セリフの連続ループ＆照れ口調誤判定を根本修正（`engram-kernel-ai v0.10.5` 対応）**
  - OpenVINO の固定シード（`rng_seed = 0`）による単調反復を毎ターン乱数シード＋自己反復リトライガードで解消し、プロンプト内の `[shy]` 表情タグ説明や一般語による気質・ロマンス誤判定を除去しました。
- **小型 NPU（`arch 3720`・11〜13 TOPS）の `おまかせ自動` 自動回避 ＆ NPU リセット案内**
  - `おまかせ自動` モードでは小型 NPU の `ZE_RESULT_ERROR_DEVICE_LOST` ハングを回避して安定な `CPU 省負荷` を自動選択します（手動 NPU 選択は引き続き可能）。

- **速度テスト・会話時の `HTTP 500 Internal Server Error` を根本修正（`engram-kernel-ai v0.10.4` 対応）**
  - 軽量ランタイム環境（`torch` なし）で `jinja2` が未導入のために `apply_chat_template()` が失敗していた不具合を、`requirements-runtime.txt` への `jinja2` 明示追加＋**`jinja2` なしでも動く純粋 Python Qwen3 ChatML フォールバック** の二重対策で完全解消しました。
  - エラー時も HTTP 500 の詳細メッセージをランチャー画面・診断ログへ表示するよう改善しています。

- **GUI が立ち上がらない不具合の根本修正（`engram-kernel-ai v0.10.3` 対応）**
  - スペースを含むフォルダパス（`OneDrive - ...` 等）で `Start-Process` 引数が分断される問題、ウィンドウが背面に隠れる問題、および起動失敗時のサイレント終了を解消しました（起動監視・自動再試行・クラッシュログ表示・コンソールフォールバックを搭載）。
- **PyTorch 未導入のクリーン環境での起動修正（`engram-kernel-ai v0.10.2+` 対応）**
  - 初回自動構築直後に `ModuleNotFoundError: No module named 'torch'` で停止する不具合を遅延インポート化により根本修正しました（旧版からの更新時もモデル重みキャッシュを引き継いで 1 キー自動更新できます）。

- **黒いコンソール画面なし！ダークテーマの高 DPI 専用 GUI ウィンドウ**
  - 初回セットアップ完了後は、`START-ENGRAM-NDIV.bat` をダブルクリックするだけで見やすい専用ランチャー画面のみが起動します（ウィンドウを閉じると裏のサーバーも綺麗に終了します）。
- **おまかせ自動 / NPU / GPU / CPU 省負荷 の手動切替 ＆ 自動記憶**
  - デスクトップ版 Core Ultra 等の小型 NPU（11〜13 TOPS）で応答が遅い場合や、GeForce / Radeon 搭載 PC でも、ラジオボタン 1 つで **`CPU 省負荷モード（4〜6スレッド制限＋BelowNormal 優先度）`** や **`GPU モード`**・**`超軽量 24L モデル`** へすぐ切り替えられ、選んだ設定は次回以降も記憶されます。
- **1 クリック「⚡ かんたん速度テスト」**
  - 実際の日本語パイロット応答の待ち時間をボタン 1 つで実測し、NPU / GPU が遅い場合は `CPU 省負荷` への切替ヒントを自動表示します。
- **NDIV ゲーム設定の 1 クリックコピー ＆ 個人パス自動マスク済ログコピー**
  - `アドレス`・`キー`・`モデル` を手打ちせずワンクリックでコピー可能。不具合報告用の診断ログも Windows ユーザー名や LAN IP を自動マスクした状態でコピーできます。

---

## 主な特徴

- **ゲーム中の FPS を奪わない省リソース設計（`--game-safe`）**
  - **高速 NPU 搭載 PC（Copilot+ PC 等）**: NPU 常駐（3D GPU 負荷 `0%`・VRAM `0 MB`・平均約 `1.7 秒` 応答）。
  - **GeForce / Radeon 搭載 PC・小型 NPU デスクトップ PC**: **`CPU 省負荷モード（4〜6 スレッド制限＋プロセス優先度 BelowNormal・VRAM 0 MB）`** により、BETA 大群との戦闘や基地動作の FPS を保護しつつ安定動作します。
- **戦術機・BETA 世界観常識のサイレント補完（純粋データ 90 チャンク）**
  - 光線級・重光線級による超低空（NOE）機動の鉄則、戦車級・要撃級・突撃級・要塞級の脅威、跳躍ユニットや 87式突撃砲・79式長刀・XINBA 支援兵装、戦友喪失後の「追悼の壁」や GIDS（因果律異常）まで、衛士の前提常識として会話へ自然に反映します。
- **男女・階級・性格の自動演じ分け ＆ ロマンス対応**
  - ゲーム側が裏で送信する長文英語プロンプトを `< 1 ms` で日本語ロールプレイ指示へ圧縮変換。女性衛士・男性衛士・性別不明訓練生の一人称や口調を演じ分け、戦友としての雑談から好意アプローチ・親密な宿舎ロマンスまで自然な日本語（＋立ち絵表情タグ `[shy]` 等）で応答します。
- **ゲーム本体フォルダへの変更ゼロ ＆ スクショ安心表示**
  - ゲーム内の **設定 ＞ AIチャット ＞ サービス「その他」** にローカル URL を貼り付けるだけで動作します。UI・診断ログともに Windows の OS ユーザー名を表示しない設計です。

---

## かんたん導入手順（Git 不要）

1. **[Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases)** から最新の **`NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.7.zip`** をダウンロードし、任意の空フォルダ（例：`C:\Games\NDIV_AI_Pack` 等、ゲーム本体とは別フォルダ推奨）へ展開します。
2. 展開先の **`START-ENGRAM-NDIV.bat`** をダブルクリックします。
   - 初回のみ、動作エンジン `engram-kernel-ai (v0.10.6)` と軽量モデル重み（約 1.5 GB）の自動セットアップ案内が表示されるので `Enter`（`Y`）で進めます（旧版から更新の方も 1 キーで `v0.10.6` へ自動更新できます）。
   - セットアップが終わると専用 GUI ランチャーが自動で開き、**`● 起動完了！（ゲーム内で会話できます）`** に変われば準備完了です。
   - 必要なら **`⚡ かんたん速度テスト`** を押して応答速度を確認し、遅ければ **`CPU 省負荷モード`** に切り替えて **`↻ このモードに切り替えて再起動`** を押してください。
3. NDIV を起動し、**`設定` ＞ `AIチャット`** で **`サービス：その他`** を選び、ランチャー画面の **`［コピー］`** ボタンから以下を貼り付けます：
   - **`アドレス`**：`http://127.0.0.1:18080/v1`
   - **`キー`**：`engram-local`
   - **`モデル`**：`ndiv_muvluv_ja`
   - **`テスト`** を押して `READY` を確認し、**`保存`** をクリックします。

詳しいオプション（`--no-gui` コンソール起動・ポート変更等）やトラブルシューティングは同梱の **[INSTALL_NDIV_JA.md](./templates/INSTALL_NDIV_JA.md)** をご覧ください。

---

## 暫定テスト版（`v0.1.0-beta.7`）フィードバックのお願い

本バージョンは実プレイヤー環境での動作・会話品質・GUI の使いやすさを確認するための **暫定テスト版** です。約 `1.1 GB` の極小 `1.7B INT4` モデルを使用しているため、まれに少し素朴・不思議な言い回しが混じることがあります。

試していただいた方は、ぜひ **[Issues（テスト報告フォーム）](https://github.com/rakutuki/ndiv-engram-ai-ja/issues/new/choose)** 等で以下をお知らせいただけると助かります！
1. 動作モード（NPU / GPU / CPU 省負荷）と **`⚡ かんたん速度テスト`** の実測秒数
2. ゲームプレイ中の軽さ（FPS 低下やカクつきの有無）
3. ラウンジ会話での立ち絵表情の切り替わり具合
4. 違和感のあったセリフや口調ズレの例（ランチャー右下の **`ログをコピー`** もご活用ください）

---

## クレジット・ライセンス・非公式免責事項

- ビルドスクリプト・ランチャー構成は Apache-2.0 ライセンスです（[LICENSE](./LICENSE)）。
- 本プロジェクトは『Never Die in Vain』（© 2026 Cigar-Frog Games）の標準カスタム API 接続機能を利用した **非公式・非商用のファン作成データパック** です。Cigar-Frog Games および株式会社 aNCHOR（『マブラヴ』シリーズ権利者）とは一切関係ありません。
- ゲーム本体のプログラム・アセット・第三者製 MOD・および商用原作シナリオの複製テキストは一切含まれていません。
- 本パックの販売・有償配布・寄付募集等の商用利用は一切禁止します。権利者またはゲーム開発者様からの要請があった場合は、速やかに公開を停止・削除いたします。
