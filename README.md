# Never Die in Vain (NDIV) 軽量ローカル日本語 AI 衛士会話パック (`ndiv_muvluv_ja.aimod`)

> [!TIP]
> **導入用ファイルは右側の [Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases) から `NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.1.zip` をダウンロードしてください。**  
> （誤って緑の `<> Code -> Download ZIP` からソース一式を落とした場合でも、直下の `START-ENGRAM-NDIV.bat` が `.aimod` を自動補完してそのまま起動できます）

> **ステータス：`v0.2.0-beta.1` 暫定テスト版（Public Beta / Pre-release — 日本語ロールプレイ専用 Dual-Core `Sidecar LoRA` 初搭載！）**  
> ゲーム本体ファイル無改変・Ollama 不要・PyTorch 不要・黒いコンソール画面なし（専用ネイティブ GUI ランチャー）・VRAM 0 MB（NPU / CPU 省負荷動作）

戦術機アクションファンゲーム **『Never Die in Vain (NDIV)』**（© 2026 Cigar-Frog Games）に標準搭載されている AI パイロット会話機能を、重いローカル LLM（Ollama 等）を使わずにマイクロカーネル型軽量 AI 基盤 **[`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai)**（約 `1.1 GB` RAM 常駐）で軽快に日本語化・ロールプレイ強化するための **純粋データ `.aimod` カートリッジ＆専用 GUI ランチャーキット** です。

非公式日本語化パッチ **[`never-die-in-vain-jp-patch`](https://github.com/rakutuki/never-die-in-vain-jp-patch)**（`user-dropbox/ja.po`）の訳語（戦術機名・BETA 種別・XINBA 技術ツリー兵装・因果律異常 GIDS 等）と 100% 表記を統一しています。

*Unofficial, pure-data Japanese worldbuilding & NPC persona `.aimod` cartridge for Never Die in Vain (NDIV)'s built-in "Other (OpenAI-compatible)" AI chat setting, powered by [`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai) (`~1.1 GB` RAM, `0 MB` VRAM on NPU / thread-capped CPU) with a beginner-friendly native GUI launcher. Zero game files modified or included.*

---

## `v0.2.0-beta.1` の主な新機能・大幅改善（日本語ロールプレイ専用 Dual-Core `Sidecar LoRA` 搭載＆精密抽出）

- **日本語ロールプレイ専用 Dual-Core `Sidecar LoRA`（`28L balanced` `2.38 MiB` ＋ `24L ultra-slim` `2.25 MiB`）を `.aimod` に初同梱（`engram-kernel-ai v0.11.0` 対応）**
  - ベースモデルを肥大化させず `1.7B` 最小コア（約 `1.1 GB` RAM・VRAM `0 MB`）のまま、OpenVINO ネイティブ C++ 2-Slot LoRA（NPU `MODE_STATIC_RANK` / GPU・CPU `MODE_AUTO`、PyTorch 不要）で衛士 7 口調アーキタイプ・20 話題・ロマンス Stage 0〜3・自然な口語コロケーションを学習させた専用アダプタを自動適用します。
  - 実機 NPU 24 ターン回帰ベンチで **LoRA 発火 `100%`・一人称/口調一致 `100%`・52K 崩壊語 `0 件`・平均 `1.87 秒` 応答** を達成しました。
- **`PersonaBridge` 精密抽出 ＆ `< 1.5 ms` 戦友・作戦記憶逆引き（`kurenai`・`SNEK`・`Saru` / `LASERJAGD` 崩壊を根本解消）**
  - 長文英語プロンプト冒頭の世界観テキストとキャラ個別調査書（`WHO YOU ARE` 直前ヘッダ含む）を分離し、クレナイ大尉の「俺／技術者」崩壊や生成パイロットの性別・タメ口ブレを根絶しました。
  - プレイヤー発言中の固有名詞（戦友名・過去作戦名など）を 30,000〜40,000 文字プロンプト後半から `< 1.5 ms` で逆引きし、直近記憶メモとして会話へ反映します。

- **これまでの主な改善（`v0.1.0-beta.2`〜`beta.7`）**
  - 生成パイロット口調自動推定・括弧なしト書き＆英単語除去、自己反復ループ解消、小型 NPU（`arch 3720`）の自動回避、クリーン環境（PyTorch/jinja2 なし）での起動安定化をすべて引き継いでいます。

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

1. **[Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases)** から最新の **`NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.1.zip`**（約 `4.4 MB`）をダウンロードし、任意の空フォルダ（例：`C:\Games\NDIV_AI_Pack` 等、ゲーム本体とは別フォルダ推奨）へ展開します。
2. 展開先の **`START-ENGRAM-NDIV.bat`** をダブルクリックします。
   - 初回のみ、動作エンジン `engram-kernel-ai (v0.11.0)` と軽量モデル重み（約 1.5 GB）の自動セットアップ案内が表示されるので `Enter`（`Y`）で進めます（旧版から更新の方も 1 キーで `v0.11.0` へ自動更新できます）。
   - セットアップが終わると専用 GUI ランチャーが自動で開き、**`● 起動完了！（ゲーム内で会話できます）`** に変われば準備完了です。
   - 必要なら **`⚡ かんたん速度テスト`** を押して応答速度を確認し、遅ければ **`CPU 省負荷モード`** に切り替えて **`↻ このモードに切り替えて再起動`** を押してください。
3. NDIV を起動し、**`設定` ＞ `AIチャット`** で **`サービス：その他`** を選び、ランチャー画面の **`［コピー］`** ボタンから以下を貼り付けます：
   - **`アドレス`**：`http://127.0.0.1:18080/v1`
   - **`キー`**：`engram-local`
   - **`モデル`**：`ndiv_muvluv_ja`
   - **`テスト`** を押して `READY` を確認し、**`保存`** をクリックします。

詳しいオプション（`--no-gui` コンソール起動・ポート変更等）やトラブルシューティングは同梱の **[INSTALL_NDIV_JA.md](./templates/INSTALL_NDIV_JA.md)** をご覧ください。

---

## 暫定テスト版（`v0.2.0-beta.1`）フィードバックのお願い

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
