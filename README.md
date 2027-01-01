# Never Die in Vain (NDIV) 軽量ローカル日本語 AI 衛士会話パック (`ndiv_muvluv_ja.aimod`)

> [!TIP]
> **導入用ファイルは右側の [Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases) から `NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.4.zip`（約 `9.0 MB`）をダウンロードしてください。**  
> （誤って緑の `<> Code -> Download ZIP` からソース一式を落とした場合でも、直下の `START-ENGRAM-NDIV.bat` が `.aimod` を自動補完してそのまま起動できます）

> **ステータス：`v0.2.0-beta.4` 暫定テスト版（Public Beta / Pre-release — 3,478件・68トピックハイブリッド対話バンク・BETA全種別/兵装/戦闘仕様 14トピック `priority=10` 大拡充・128チャンクL2確定戦術知識＆交際中ロマンス暴走抑制！）**  
> ゲーム本体ファイル無改変・バニラ Co-op 100% 互換（`MODS DIFFER` なし）・Ollama 不要・PyTorch 不要・黒いコンソール画面なし（専用ネイティブ GUI ランチャー）・VRAM 0 MB（NPU / CPU 省負荷動作）

戦術機アクションファンゲーム **『Never Die in Vain (NDIV)』**（© Cigar-Frog Games / CC BY-NC 4.0）に標準搭載されている AI パイロット会話機能を、重いローカル LLM（Ollama 等）を使わずにマイクロカーネル型軽量 AI 基盤 **[`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai)（`v0.12.2`）**（約 `1.1〜1.5 GB` RAM 常駐）で軽快に日本語化・ロールプレイ強化するための **純粋データ `.aimod` カートリッジ＆専用 GUI ランチャーキット** です。

非公式日本語化パッチ **[`never-die-in-vain-jp-patch`](https://github.com/rakutuki/never-die-in-vain-jp-patch)**（`user-dropbox/ja.po`）の訳語（戦術機名・BETA 種別・XINBA 技術ツリー兵装・因果律異常 GIDS・作戦名・コールサイン・地名等）と 100% 表記を統一しています。

*Unofficial, strictly non-commercial, pure-data Japanese worldbuilding, hybrid DialogueBank & NPC persona `.aimod` cartridge for Never Die in Vain (NDIV)'s built-in "Other (OpenAI-compatible)" AI chat setting, powered by [`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai) (`v0.12.2`, `~1.1–1.5 GB` RAM, `0 MB` VRAM on NPU / thread-capped CPU) with a beginner-friendly native GUI launcher. Zero game files modified or included (100% vanilla Co-op compatible, zero `MODS DIFFER`).*

---

## `v0.2.0-beta.4` の主な新機能・大幅改善（`engram-kernel-ai v0.12.2` 対応）

- **3,478件・68トピックのハイブリッド構造化対話バンク（BETA全種別・兵装・ゲーム仕様 14トピック `priority=10` 新設）**
  - 実機プレイで要望の強かった **BETA 各級の具体的な脅威・倒し方と NDIV 実戦仕様**（光線級・重光線級、突撃級の正面甲殻と側背面回り込み、戦車級の物量・スピン振り落とし、要撃級の高速前肢カウンター、要塞級の強酸刺針と中隊集中砲火、兵士級・闘士級とハイヴ坑道・HORDE、87式/AMWS-21 の 36mm/120mm 切替・支援砲、79式長刀・92式盾・刃付き盾 `JIAN`、92式/MLTMS-18/フェニックス/AIM-54CPP と光線級迎撃、第1〜第3世代戦術機・A-10・F-14・Su系・J-20・F-47・共同開発機、制限高度 `CEIL`・超低空 `NOE`、FARP 前進補給点、レーダー・編隊ロック・データリンク、R&D SL/GE 開発とカスタム塗装）の **14 専門トピック（全 `priority=10`・784 件）** を新設しました。
  - `engram-kernel-ai v0.12.2` の `priority` 優先度ルーティングにより、「光線級は怖いよな」が汎用感情トピック（「怖い」）に誤吸着される問題や、「嫌いなBETAはなに？」の取りこぼしを完全解消し、平均 **`17〜19 ms`** で衛士らしい的確な戦術回答を即答します（NPU / CPU 両環境 **68/68 ターン 100% PASS**）。
- **128 チャンク L2 確定戦術知識 ＆ 交際中（`intimacy_stage >= 2`）のロマンス暴走抑制**
  - 平文一次ソース（`ja.po`・`FAQ.txt`・`CHANGELOG.txt`）から構造化した実戦仕様チャンクを追加し、L2 ナレッジ DB を **128 チャンク** へ拡充しました。
  - `persona_rules.json` の `domain_focus_keywords` と `engram-kernel-ai v0.12.2` の連動により、交際中・約束済みの恋人パートナーへバンク未収録の戦術質問を投げた場合でも、甘えてはぐらかす（「よく分からないけど…」）暴走を抑制し、L2 確定知識を踏まえた頼れる衛士口調で的確に応答します。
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
- **戦術機・BETA 世界観常識のサイレント補完（純粋データ 128 チャンク）**
  - 光線級・重光線級による超低空（NOE）機動の鉄則、戦車級・要撃級・突撃級・要塞級の脅威、跳躍ユニットや 87式突撃砲・79式長刀・XINBA 支援兵装、戦友喪失後の「追悼の壁」や GIDS（因果律異常）まで、衛士の前提常識として会話へ自然に反映します。
- **男女・階級・性格の自動演じ分け ＆ ロマンス対応**
  - ゲーム側が裏で送信する長文プロンプトを `< 1.5 ms` で日本語ロールプレイ指示へ圧縮変換。女性衛士・男性衛士・性別不明訓練生の一人称や口調を演じ分け、戦友としての雑談から好意アプローチ・親密な宿舎ロマンスまで自然な日本語（＋立ち絵表情タグ `[shy]` 等）で応答します。
- **ゲーム本体フォルダへの変更ゼロ ＆ スクショ安心表示**
  - ゲーム内の **設定 ＞ AIチャット ＞ サービス「その他」** にローカル URL を貼り付けるだけで動作します。UI・診断ログともに Windows の OS ユーザー名を表示しない設計です。

---

## かんたん導入手順（Git 不要）

1. **[Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases)** から最新の **`NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.4.zip`**（約 `9.0 MB`）をダウンロードし、任意の空フォルダ（例：`C:\Games\NDIV_AI_Pack` 等、ゲーム本体とは別フォルダ推奨）へ展開します。
2. 展開先の **`START-ENGRAM-NDIV.bat`** をダブルクリックします。
   - 初回のみ、動作エンジン **`engram-kernel-ai (v0.12.2)`** と軽量モデル重み（約 1.5 GB）の自動セットアップ案内が表示されるので `Enter`（`Y`）で進めます（旧版 `v0.1.0-beta.*` / `v0.2.0-beta.1`〜`beta.3` から更新の方も 1 キーで `v0.12.2` へ自動更新され、モデル重みキャッシュも引き継がれます）。
   - セットアップが終わると専用 GUI ランチャーが自動で開き、**`● 起動完了！（ゲーム内で会話できます）`** に変われば準備完了です。
   - 必要なら **`⚡ かんたん速度テスト`** を押して応答速度を確認し、遅ければ **`CPU 省負荷モード`** に切り替えて **`↻ このモードに切り替えて再起動`** を押してください。
3. NDIV を起動し、**`設定` ＞ `AIチャット`** で **`サービス：その他`** を選び、ランチャー画面の **`［コピー］`** ボタンから以下を貼り付けます：
   - **`アドレス`**：`http://127.0.0.1:18088/v1`
   - **`キー`**：`engram-local`
   - **`モデル`**：`ndiv_muvluv_ja`
   - **`テスト`** を押して `READY` を確認し、**`保存`** をクリックします。

詳しいオプション（`--no-gui` コンソール起動・ポート変更等）やトラブルシューティングは同梱の **[INSTALL_NDIV_JA.md](./templates/INSTALL_NDIV_JA.md)** をご覧ください。

---

## 暫定テスト版（`v0.2.0-beta.4`）フィードバックのお願い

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
