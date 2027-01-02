# Never Die in Vain (NDIV) 軽量ローカル日本語 AI 衛士会話パック (`ndiv_muvluv_ja.aimod`)

> [!TIP]
> **導入用ファイルは右側の [Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases) から `NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.5.zip`（約 `9.1 MB`）をダウンロードしてください。**  
> （誤って緑の `<> Code -> Download ZIP` からソース一式を落とした場合でも、直下の `START-ENGRAM-NDIV.bat` が `.aimod` を自動補完してそのまま起動できます）

> **ステータス：`v0.2.0-beta.5` 暫定テスト版（Public Beta / Pre-release — 3,986 件・84 トピックハイブリッド対話バンク `hybrid_bank_first` 既定・244 チャンク L2 確定戦術知識・ダイエジェティック・メタ 8 トピック・`engram-kernel-ai v1.0.0` GA ＆ `Tier-M 4B` GPU モード対応！）**  
> ゲーム本体ファイル無改変・バニラ Co-op 100% 互換（`MODS DIFFER` なし）・Ollama 不要・PyTorch 不要・黒いコンソール画面なし（専用ネイティブ GUI ランチャー）・VRAM 0 MB（NPU / CPU 省負荷動作）

戦術機アクションファンゲーム **『Never Die in Vain (NDIV)』**（© Cigar-Frog Games / CC BY-NC 4.0）に標準搭載されている AI パイロット会話機能を、重いローカル LLM（Ollama 等）を使わずにマイクロカーネル型軽量 AI 基盤 **[`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai)（`v1.0.0` GA）**（約 `1.1〜1.5 GB` RAM 常駐）で軽快に日本語化・ロールプレイ強化するための **純粋データ `.aimod` カートリッジ＆専用 GUI ランチャーキット** です。

非公式日本語化パッチ **[`never-die-in-vain-jp-patch`](https://github.com/rakutuki/never-die-in-vain-jp-patch)**（`user-dropbox/ja.po`）の訳語（戦術機名・BETA 種別・XINBA 技術ツリー兵装・因果律異常 GIDS・作戦名・コールサイン・地名等）と 100% 表記を統一しています。

*Unofficial, strictly non-commercial, pure-data Japanese worldbuilding, hybrid DialogueBank (`3,986` entries / `84` topics, `hybrid_bank_first` default), 244-chunk L2 knowledge & NPC persona `.aimod` cartridge for Never Die in Vain (NDIV)'s built-in "Other (OpenAI-compatible)" AI chat setting, powered by [`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai) (`v1.0.0` GA, `~1.1–1.5 GB` RAM and `0 MB` VRAM on NPU / thread-capped CPU, with opt-in `tier-m-4b` GPU mode) and a beginner-friendly native GUI launcher. Zero game files modified or included (100% vanilla Co-op compatible, zero `MODS DIFFER`).*

---

## `v0.2.0-beta.5` の主な新機能・大幅改善（`engram-kernel-ai v1.0.0` GA 対応）

- **3,986 件・84 トピックのハイブリッド構造化対話バンク ＆ `hybrid_bank_first` 既定化**
  - `data/dialogue_bank.json` および `.aimod` `manifest.json` の双方で `dialogue_bank.mode = "hybrid_bank_first"` を既定化しました。定型話題・BETA 戦術・兵装・操作・ダイエジェティックメタ・労い会話は **`24〜28 ms`** で 100% 事実厳密に即答しつつ、バンク外の自由会話・個別相談は LLM（`balanced 1.7B` または `tier-m-4b 4B`）へシームレスにフォールバックします（`tier-m-4b` では全問平均遅延を **`-41.8%`** 短縮）。
  - さらに `romance_ask`／`love_confession` の相互排他整理、`rely_on_me` トリガー拡張、高親密度での労い会話（`rest_care_talk`・59 件：戦友段階 `0..1` と交際段階 `2..3` 分離）を追加しました。
- **ダイエジェティック・メタ 8 トピック（`priority=15`・216 件）で世界観を壊さず質問に回答**
  - 戦闘操作・無線操作・戦死／脱出（パーマデス）・好感度システム・GIDS（因果律異常）・Co-op／カスタム衛士・アプデ／パッチ確認（`meta_diegetic_update_patch`）・AI 自己言及ガード（`meta_diegetic_identity_ai`）の **8 トピック** を衛士の台詞として自然に案内します。未発表アプデ日程の捏造や第四の壁崩壊を防ぎつつ、外部 AI 接続手順の質問は L2 確定手順へ正しくルーティングします。
- **244 チャンク L2 確定戦術知識 ＆ Stage-33 5 セクション文脈抽出・装備/SL 開発アドバイザ**
  - L2 ナレッジ DB を `128` → **`244` チャンク** へ大幅拡充。NDIV が送信する 5 セクションのプロフィールから実戦績・出撃回数・搭乗機・兵装スロットを抽出し、訓練生プロローグ保護（未発生の戦死・ネタバレ抑止）や序盤の装備構成・機体選定・SL/GE 開発優先度の助言を的確に行います。
- **`engram-kernel-ai v1.0.0` GA ＆ `Tier-M 4B` GPU モード完全対応**
  - 通常プレイは **`balanced (1.7B)`＋NPU／CPU 省負荷**（VRAM `0 MB`・Private 約 `1.08 GB`・3D 描画と完全分離）を推奨しつつ、ラウンジでの自由会話表現力を高めたい場合はランチャーから **`tier-m-4b`（4B・GPU モード）** を選択可能になりました（未導入モデルの事前ブロック保護付き）。
  - エンジン側の日本語 L2 検索意図リランキング、CP932/GB2312 簡体字・熟語カルク浄化（最終 21 問 × 2 構成で **CJK Clean 100%**）、丁寧語否定活用補正、標準ドシエ保護、`trigger.vec` 258 B 整合（`lint-mod` **8/8 PASS**）に対応しています。
- **NDIV 全 5 大 AI ルート ＆ 専用ポート `http://127.0.0.1:18088/v1` 分離・バニラ Co-op 100% 互換**
  - ① 接続テスト（`READY` `< 3 ms`）、② 通常会話・ロマンス・ダイエジェティックメタ、③ ラウンジ自律 2 ビート声かけ、④ ランダム生成衛士の初回人物調査書（英語 2 人称）、⑤ カスタム作戦 JSON プランナー（`ndiv.plan.1`）のすべてに対応。ゲーム本体の `data/*` を一切改変しないため `MODS DIFFER` は発生しません。

---

## 主な特徴

- **黒いコンソール画面なし・高 DPI 専用 GUI ランチャー ＆ ゲーム共存設計（`--game-safe`）**
  - **高速 NPU 搭載 PC（Copilot+ PC 等）**: NPU 常駐（3D GPU 負荷 `0%`・VRAM `0 MB`）。
  - **GeForce / Radeon 搭載 PC・小型 NPU デスクトップ PC**: ラジオボタン 1 つで **`CPU 省負荷モード（4〜6 スレッド制限＋プロセス優先度 BelowNormal・VRAM 0 MB）`** や **`GPU モード（`balanced` / `tier-m-4b`）`**・**`超軽量 24L モデル`** へ切替＆自動記憶可能。**`⚡ かんたん速度テスト`** と 1 クリック設定コピー・個人パス自動マスク済み診断ログコピーも搭載。
- **戦術機・BETA 世界観常識のサイレント補完（純粋データ 244 チャンク）**
  - 光線級・重光線級による超低空（NOE）機動の鉄則、BETA 全種別の脅威、跳躍ユニット・87式突撃砲・79式長刀・XINBA 支援兵装、序盤の SL/GE 開発優先度、戦友喪失後の「追悼の壁」や GIDS（因果律異常）まで、衛士の前提常識として自然に会話へ反映します。
- **男女・階級・固定 17 NPC・現役／訓練生の自動演じ分け ＆ ロマンス対応**
  - `ja.po` 全 17 固定 NPC の実機ヘッダー完全一致と 315 語の動的日本語スロット変換（作戦名／コールサイン／地名）を搭載。男女衛士・訓練生の一人称・口調を演じ分け、雑談から親密な宿舎ロマンス・立ち絵表情タグ（`[shy]` 等）まで自然な日本語で応答します。
- **ゲーム本体フォルダへの変更ゼロ ＆ スクショ安心表示**
  - ゲーム内の **設定 ＞ AIチャット ＞ サービス「その他」** にローカル URL を貼り付けるだけで動作します。UI・診断ログともに Windows の OS ユーザー名を表示しない設計です。

---

## かんたん導入手順（Git 不要）

1. **[Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases)** から最新の **`NDIV_Engram_MuvLuv_JA_Pack_v0.2.0-beta.5.zip`**（約 `9.1 MB`）をダウンロードし、任意の空フォルダ（例：`C:\Games\NDIV_AI_Pack` 等、ゲーム本体とは別フォルダ推奨）へ展開します。
2. 展開先の **`START-ENGRAM-NDIV.bat`** をダブルクリックします。
   - 初回のみ、動作エンジン **`engram-kernel-ai (v1.0.0)`** と軽量モデル重み（約 1.5 GB）の自動セットアップ案内が表示されるので `Enter`（`Y`）で進めます（旧版 `v0.10.x`〜`v0.12.2` から更新の方も 1 キーで `v1.0.0` へ自動更新され、モデル重みキャッシュも引き継がれます）。
   - セットアップが終わると専用 GUI ランチャーが自動で開き、**`● 起動完了！（ゲーム内で会話できます）`** に変われば準備完了です。
   - 必要なら **`⚡ かんたん速度テスト`** を押して応答速度を確認し、遅ければ **`CPU 省負荷モード`** に切り替えて **`↻ このモードに切り替えて再起動`** を押してください。
3. NDIV を起動し、**`設定` ＞ `AIチャット`** で **`サービス：その他`** を選び、ランチャー画面の **`［コピー］`** ボタンから以下を貼り付けます：
   - **`アドレス`**：`http://127.0.0.1:18088/v1`
   - **`キー`**：`engram-local`
   - **`モデル`**：`ndiv_muvluv_ja`
   - **`テスト`** を押して `READY` を確認し、**`保存`** をクリックします。

詳しいオプション（`tier-m-4b` GPU モード切替時の注意点・`--no-gui` コンソール起動・ポート変更等）やトラブルシューティングは同梱の **[INSTALL_NDIV_JA.md](./templates/INSTALL_NDIV_JA.md)** をご覧ください。

---

## 既知の限界（Known Limitations）

- **バンク外の自由入力におけるモデル規模差**: 定型・戦術・ダイエジェティックメタは `hybrid_bank_first` により `1.7B` でも高速・高精度に応答しますが、バンク外の複雑な自由会話や長文カスタム経歴の複合質問では、`balanced (1.7B)` で文脈のズレ・語尾ゆらぎが出る場合があります（自由会話精度を重視する場合は `tier-m-4b` をご利用ください）。`tier-m-4b` でも 1 発言に 2 つの異なる質問を重ねた場合、後半の話題を取りこぼすケースが確認されています。
- **`tier-m-4b` 使用時の GPU / UMA 共有負荷**: 統合メモリ（UMA）ノート PC で `tier-m-4b`（GPU モード）を使うと、推論中に共有 GPU メモリ約 `2.6〜3.4 GB` と iGPU 演算帯域を 3D 描画と共有します。戦闘中の FPS 重視時は通常推奨の `balanced (1.7B)`（NPU または CPU 省負荷）をお使いください。
- **記号サニタイズと外部 AI 設定案内の経路**: セリフ整形フィルタが引用符（`「」`）を除去するため、案内文の括弧が外れる場合があります。また外部 AI 接続手順そのものの質問は現在 L2 知識経由の LLM 応答となっており、単発 `< 30 ms` バンク化は今後の改善予定です。

---

## 暫定テスト版（`v0.2.0-beta.5`）フィードバックのお願い

本バージョンは実プレイヤー環境での動作・会話品質・GUI の使いやすさを確認するための **暫定テスト版** です。試していただいた方は、ぜひ **[Issues（テスト報告フォーム）](https://github.com/rakutuki/ndiv-engram-ai-ja/issues/new/choose)** 等で以下をお知らせいただけると助かります！
1. 動作モード（NPU / GPU [`balanced` / `tier-m-4b`] / CPU 省負荷）と **`⚡ かんたん速度テスト`** の実測秒数
2. ゲームプレイ中の軽さ（FPS 低下やカクつきの有無）
3. ラウンジ会話・自律声かけでの立ち絵表情の切り替わり具合
4. 違和感のあったセリフや口調ズレの例（ランチャー右下の **`ログをコピー`** もご活用ください）

---

## クレジット・ライセンス・完全非商用・非公式免責事項

- ビルドスクリプト・ランチャー構成は Apache-2.0 ライセンスです（[LICENSE](./LICENSE)）。
- **完全非商用（Strictly Non-Commercial）**: 本パックは完全無償・非商用のファン制作純粋データパックです。**有償販売・寄付・チップ・有料限定配布等の金銭授受は一切禁止**します。
- **ゲーム原作クレジット**: 対応ゲーム **『Never Die in Vain (NDIV)』** は **Cigar-Frog Games** により制作・公開されています（[公式 itch.io ページ](https://ndiv.itch.io/neverdieinvain)）。NDIV のオリジナル制作物・文章設定の権利は Cigar-Frog Games に帰属し（[CC BY-NC 4.0](https://creativecommons.org/licenses/by-nc/4.0/)）、ゲーム内第三者アセット・XINBA 技術ツリーおよび『マブラヴ（Muv-Luv）』シリーズの版権 IP は株式会社 aNCHOR をはじめそれぞれの権利者に帰属します。
- 本プロジェクトは Cigar-Frog Games および株式会社 aNCHOR とは一切関係のない非公式ファンパックです。ゲーム本体のプログラム・アセット・第三者製 MOD・および商用原作シナリオの複製テキストは一切含まれていません。権利者またはゲーム開発者様からの要請があった場合は、速やかに公開を停止・削除いたします。
