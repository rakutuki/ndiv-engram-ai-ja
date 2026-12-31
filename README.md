# Never Die in Vain (NDIV) 軽量ローカル日本語 AI 衛士会話パック (`ndiv_muvluv_ja.aimod`)

> [!TIP]
> **導入用ファイルは右側の [Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases) から `NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.3.zip`（約 `8.9 MB`）をダウンロードしてください。**  
> （誤って緑の `<> Code -> Download ZIP` からソース一式を落とした場合でも、直下の `START-ENGRAM-NDIV.bat` が `.aimod` を自動補完してそのまま起動できます）

> **ステータス：`v0.2.0-beta.3` 暫定テスト版（Public Beta / Pre-release — 2,694件・54トピックハイブリッド対話バンク・全17固定NPC実ヘッダー完全一致・作戦名/戦友名スマートスロット振り分け＆専用ポート `:18088` 分離！）**  
> ゲーム本体ファイル無改変・バニラ Co-op 100% 互換（`MODS DIFFER` なし）・Ollama 不要・PyTorch 不要・黒いコンソール画面なし（専用ネイティブ GUI ランチャー）・VRAM 0 MB（NPU / CPU 省負荷動作）

戦術機アクションファンゲーム **『Never Die in Vain (NDIV)』**（© Cigar-Frog Games / CC BY-NC 4.0）に標準搭載されている AI パイロット会話機能を、重いローカル LLM（Ollama 等）を使わずにマイクロカーネル型軽量 AI 基盤 **[`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai)（`v0.12.1`）**（約 `1.1〜1.5 GB` RAM 常駐）で軽快に日本語化・ロールプレイ強化するための **純粋データ `.aimod` カートリッジ＆専用 GUI ランチャーキット** です。

非公式日本語化パッチ **[`never-die-in-vain-jp-patch`](https://github.com/rakutuki/never-die-in-vain-jp-patch)**（`user-dropbox/ja.po`）の訳語（戦術機名・BETA 種別・XINBA 技術ツリー兵装・因果律異常 GIDS・作戦名・コールサイン・地名等）と 100% 表記を統一しています。

*Unofficial, strictly non-commercial, pure-data Japanese worldbuilding, hybrid DialogueBank & NPC persona `.aimod` cartridge for Never Die in Vain (NDIV)'s built-in "Other (OpenAI-compatible)" AI chat setting, powered by [`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai) (`v0.12.1`, `~1.1–1.5 GB` RAM, `0 MB` VRAM on NPU / thread-capped CPU) with a beginner-friendly native GUI launcher. Zero game files modified or included (100% vanilla Co-op compatible, zero `MODS DIFFER`).*

---

## `v0.2.0-beta.3` の主な新機能・大幅改善（`engram-kernel-ai v0.12.1` 対応）

- **2,694件・54トピックのハイブリッド構造化対話バンク（平均 `12 ms` 即答 ＆ 実地プレイテスト自由入力12話題大補強）**
  - ゲーム内の定型選択肢・自律声かけに加え、実地プレイテストで実際に打ち込まれた自由入力話題（コックピットのお守り・消灯前の二人きりの語らい・直球の愛の告白・雪原vs市街地戦の戦術論・残弾＆推進剤の帰投配分・もし衛士でなかったらのIF職業・格納庫の野良猫・朝一番の冷えたコックピット・僚機への信頼吐露・生還の約束・一番脅威なBETA種別談義・次の出撃先の相談、計 24 の定番自由話題＋`私と付き合わないか？` 等の活用形）を含む計 **2,694 件・54 トピック** の純粋データ対話バンクを搭載し、平均 **`11〜13 ms`** でキャラクター崩壊ゼロの自然な衛士セリフを即答します（重複回避 LRU ローテーション付き）。
  - 階層適応型 `mode="auto"` により、`1.7B` コアではハイブリッド即答＋文体アンカー自由生成、将来の `>= 3B` 上位コアでは同一 `.aimod` のまま自動的に文体アンカー付き自由生成へ切り替わります。
- **日本語パッチ `ja.po` 全 17 固定 NPC 実機ヘッダー完全一致（月影・隼の口調ズレ根絶）**
  - `ja.po` で `sheet.rank` を持たない `tsukikage`（二番機）／`hayabusa`（戦術機中隊）や翻訳コールサイン形式でも単一行ヘッダー優先解決により 100% 固有 ID を識別し、`last_sortie`・`worried_about_you`・`compliment`・`are_we_okay` を含む全主要メニューで一人称・二人称（月影：`私/お前`、隼：`あたし/あんた`）を一切ブレさせません。ランダム生成の現役衛士が「訓練生」「練習機の吹雪」と誤認される現象も引き続き完全ゼロです。
- **作戦名／戦友名スマートスロット振り分け ＆ 315 語の動的日本語スロット変換**
  - `ja.po` 準拠の **315 語** 対訳辞書（作戦名 119・コールサイン 116・地名 80）と辞書駆動の `mission|comrade` スマート振り分けを搭載。`LASERJAGD - HORDEのことだが。気持ちの整理はついたか？` で戦死者文脈がない場合は `{mission}` 単独回想（`レーザーヤークト作戦・大群`）へ、戦死者記録がある場合は `{mission}`＋`{comrade}` 併用セリフへ自動ルーティングされ、作戦名の人物誤認・英語残存がゼロになりました。
- **NDIV 全 5 大 AI ルート完全対応**
  - ① 接続テスト（`READY` `< 3 ms`）、② 通常会話・ロマンス・未解禁検閲回避、③ ラウンジ自律 2 ビート声かけ（改行 2 行＋行頭 `[mood]`）、④ ランダム生成衛士の初回人物調査書（英語 2 人称 400 文字以上）、⑤ カスタム作戦 JSON プランナー（`ndiv.plan.1`）のすべてに対応しています。
- **実バックボーン整合 Top-8 レイヤ `Sidecar LoRA`（`28L` `4.76 MiB` / `24L` `4.51 MiB`）**
  - 実際に推論する INT4 バックボーン重みと整合させた Top-8 レイヤ OpenVINO ネイティブ `Sidecar LoRA`（PyTorch 不要）を `.aimod` に同梱し、辞書外の自由入力でも自然な衛士口調を補強します。
- **専用ポート `http://127.0.0.1:18088/v1` 分離 ＆ バニラ Co-op 100% 互換**
  - 他ツール（`:18080`）と衝突しない専用ポート `:18088` ＋ `--startup-nonce` を採用。ゲーム本体の `data/*`（`Multiplayer key: yes`）を一切改変しないため `MODS DIFFER` が発生せず、バニラ環境のマルチプレイ Co-op にそのまま参加できます。

---

## 主な特徴

- **黒いコンソール画面なし・高 DPI 専用 GUI ランチャー ＆ ゲーム共存設計（`--game-safe`）**
  - **高速 NPU 搭載 PC（Copilot+ PC 等）**: NPU 常駐（3D GPU 負荷 `0%`・VRAM `0 MB`）。
  - **GeForce / Radeon 搭載 PC・小型 NPU デスクトップ PC**: ラジオボタン 1 つで **`CPU 省負荷モード（4〜6 スレッド制限＋プロセス優先度 BelowNormal・VRAM 0 MB）`** や **`GPU モード`**・**`超軽量 24L モデル`** へ切替＆自動記憶可能。**`⚡ かんたん速度テスト`** と 1 クリック設定コピー・個人パス自動マスク済み診断ログコピーも搭載。
- **戦術機・BETA 世界観常識のサイレント補完（純粋データ 90 チャンク）**
  - 光線級・重光線級による超低空（NOE）機動の鉄則、戦車級・要撃級・突撃級・要塞級の脅威、跳躍ユニットや 87式突撃砲・79式長刀・XINBA 支援兵装、戦友喪失後の「追悼の壁」や GIDS（因果律異常）まで、衛士の前提常識として会話へ自然に反映します。
- **男女・階級・性格の自動演じ分け ＆ ロマンス対応**
  - ゲーム側が裏で送信する長文プロンプトを `< 1.5 ms` で日本語ロールプレイ指示へ圧縮変換。女性衛士・男性衛士・性別不明訓練生の一人称や口調を演じ分け、戦友としての雑談から好意アプローチ・親密な宿舎ロマンスまで自然な日本語（＋立ち絵表情タグ `[shy]` 等）で応答します。
- **ゲーム本体フォルダへの変更ゼロ ＆ スクショ安心表示**
  - ゲーム内の **設定 ＞ AIチャット ＞ サービス「その他」** にローカル URL を貼り付けるだけで動作します。UI・診断ログともに Windows の OS ユーザー名を表示しない設計です。

---

## かんたん導入手順（Git 不要）

1. **[Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases)** から最新の **`NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.3.zip`**（約 `8.9 MB`）をダウンロードし、任意の空フォルダ（例：`C:\Games\NDIV_AI_Pack` 等、ゲーム本体とは別フォルダ推奨）へ展開します。
2. 展開先の **`START-ENGRAM-NDIV.bat`** をダブルクリックします。
   - 初回のみ、動作エンジン **`engram-kernel-ai (v0.12.1)`** と軽量モデル重み（約 1.5 GB）の自動セットアップ案内が表示されるので `Enter`（`Y`）で進めます（旧版 `v0.1.0-beta.*` / `v0.2.0-beta.1` / `v0.2.0-beta.2` から更新の方も 1 キーで `v0.12.1` へ自動更新され、モデル重みキャッシュも引き継がれます）。
   - セットアップが終わると専用 GUI ランチャーが自動で開き、**`● 起動完了！（ゲーム内で会話できます）`** に変われば準備完了です。
   - 必要なら **`⚡ かんたん速度テスト`** を押して応答速度を確認し、遅ければ **`CPU 省負荷モード`** に切り替えて **`↻ このモードに切り替えて再起動`** を押してください。
3. NDIV を起動し、**`設定` ＞ `AIチャット`** で **`サービス：その他`** を選び、ランチャー画面の **`［コピー］`** ボタンから以下を貼り付けます：
   - **`アドレス`**：`http://127.0.0.1:18088/v1`
   - **`キー`**：`engram-local`
   - **`モデル`**：`ndiv_muvluv_ja`
   - **`テスト`** を押して `READY` を確認し、**`保存`** をクリックします。

詳しいオプション（`--no-gui` コンソール起動・ポート変更等）やトラブルシューティングは同梱の **[INSTALL_NDIV_JA.md](./templates/INSTALL_NDIV_JA.md)** をご覧ください。

---

## 暫定テスト版（`v0.2.0-beta.3`）フィードバックのお願い

本バージョンは実プレイヤー環境での動作・会話品質・GUI の使いやすさを確認するための **暫定テスト版** です。定型選択肢・定番話題は平均 `12 ms` の構造化対話バンクで応答し、未収録の自由入力は極小 `1.7B INT4` コア＋Top-8 LoRA で生成します。

試していただいた方は、ぜひ **[Issues（テスト報告フォーム）](https://github.com/rakutuki/ndiv-engram-ai-ja/issues/new/choose)** 等で以下をお知らせいただけると助かります！
1. 動作モード（NPU / GPU / CPU 省負荷）と **`⚡ かんたん速度テスト`** の実測秒数
2. ゲームプレイ中の軽さ（FPS 低下やカクつきの有無）
3. ラウンジ会話・自律声かけでの立ち絵表情の切り替わり具合
4. 違和感のあったセリフや口調ズレの例（ランチャー右下の **`ログをコピー`** もご活用ください）

---

## クレジット・ライセンス・完全非商用・非公式免責事項

- ビルドスクリプト・ランチャー構成は Apache-2.0 ライセンスです（[LICENSE](./LICENSE)）。
- **完全非商用（Strictly Non-Commercial）**: 本パックは完全無償・非商用のファン制作純粋データパックです。**有償販売・寄付・チップ・有料限定配布等の金銭授受は一切禁止**します。
- **ゲーム原作クレジット**: 対応ゲーム **『Never Die in Vain (NDIV)』** は **Cigar-Frog Games** により制作・公開されています（[公式 itch.io ページ](https://ndiv.itch.io/neverdieinvain)）。NDIV のオリジナル制作物・文章設定の権利は Cigar-Frog Games に帰属し（[CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)）、ゲーム内第三者アセット・XINBA 技術ツリーおよび『マブラヴ（Muv-Luv）』シリーズの版権 IP は株式会社 aNCHOR をはじめそれぞれの権利者に帰属します。
- 本プロジェクトは Cigar-Frog Games および株式会社 aNCHOR とは一切関係のない非公式ファンパックです。ゲーム本体のプログラム・アセット・第三者製 MOD・および商用原作シナリオの複製テキストは一切含まれていません。権利者またはゲーム開発者様からの要請があった場合は、速やかに公開を停止・削除いたします。
