# Never Die in Vain (NDIV) 軽量ローカル日本語 AI 衛士会話パック (`ndiv_muvluv_ja.aimod`)

> **ステータス：`v0.1.0-beta.1` 暫定テスト版（Public Beta / Pre-release）**  
> ゲーム本体ファイル無改変・Ollama 不要・VRAM 0 MB（NPU / CPU 省スレッド動作）

戦術機アクションファンゲーム **『Never Die in Vain (NDIV)』**（© 2026 Cigar-Frog Games）に標準搭載されている AI パイロット会話機能を、重いローカル LLM（Ollama 等）を使わずにマイクロカーネル型軽量 AI 基盤 **[`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai)**（約 `1.1 GB` RAM 常駐）で軽快に日本語化・ロールプレイ強化するための **純粋データ `.aimod` カートリッジ＆ワンクリック起動キット** です。

非公式日本語化パッチ **[`never-die-in-vain-jp-patch`](https://github.com/rakutuki/never-die-in-vain-jp-patch)**（`user-dropbox/ja.po`）の訳語（戦術機名・BETA 種別・XINBA 技術ツリー兵装・因果律異常 GIDS 等）と 100% 表記を統一しています。

*Unofficial, pure-data Japanese worldbuilding & NPC persona `.aimod` cartridge for Never Die in Vain (NDIV)'s built-in "Other (OpenAI-compatible)" AI chat setting, powered by [`engram-kernel-ai`](https://github.com/rakutuki/engram-kernel-ai) (`~1.1 GB` RAM, `0 MB` VRAM on NPU / thread-capped CPU). Zero game files modified or included.*

---

## 主な特徴

- **ゲーム中の FPS を奪わない省リソース設計（`--game-safe`）**
  - **NPU 搭載 PC（Core Ultra 等 Copilot+ PC）**: NPU 常駐（3D GPU 負荷 `0%`・VRAM `0 MB`・平均約 `1.7 秒` 応答）。
  - **GeForce / Radeon 搭載の一般的なゲーミング PC（NPU なし）**: 自動で **省スレッド CPU モード（`4〜6` スレッド制限＋プロセス優先度 `BelowNormal`・VRAM `0 MB`）** に切り替わり、BETA 大群との戦闘や基地動作を邪魔しません（Intel Arc / Iris Xe 機では GPU モードも自動利用可）。
- **戦術機・BETA 世界観常識のサイレント補完（純粋データ 90 チャンク）**
  - 光線級・重光線級による超低空（NOE）機動の鉄則、戦車級・要撃級・突撃級・要塞級の脅威、跳躍ユニットや 87式突撃砲・79式長刀・XINBA 支援兵装、戦友喪失後の「追悼の壁」や GIDS（因果律異常）まで、衛士の前提常識として会話へ自然に反映します。
- **男女・階級・性格の自動演じ分け ＆ ロマンス対応**
  - ゲーム側が裏で送信する長文英語プロンプトを `< 1 ms` で日本語ロールプレイ指示へ圧縮変換。女性衛士・男性衛士・性別不明訓練生の一人称や口調を演じ分け、戦友としての雑談から好意アプローチ・親密な宿舎ロマンスまで自然な日本語（＋立ち絵表情タグ `[shy]` 等）で応答します。
- **ゲーム本体フォルダへの変更ゼロ ＆ スクショ安心表示**
  - ゲーム内の **設定 ＞ AIチャット ＞ サービス「その他」** にローカル URL を入力するだけで動作します。起動コンソールには Windows の OS ユーザー名を一切表示しないため、そのままスクリーンショットを共有しても安全です。

---

## かんたん導入手順（Git 不要）

1. **[Releases ページ](https://github.com/rakutuki/ndiv-engram-ai-ja/releases)** から最新の **`NDIV_Engram_MuvLuv_JA_Pack_v0.1.0-beta.1.zip`** をダウンロードし、任意の空フォルダ（例：`C:\Games\NDIV_AI_Pack` 等、ゲーム本体とは別フォルダ推奨）へ展開します。
2. 展開先の **`START-ENGRAM-NDIV.bat`** をダブルクリックします。
   - 初回のみ、動作エンジン `engram-kernel-ai (v0.10.0)` と軽量モデル重み（約 1.5 GB）の自動セットアップ案内が表示されるので `Enter`（`Y`）で進めます。
   - `[ek_cli serve] Core ready` と表示されたら起動完了です（プレイ中はウィンドウを開いたままにします）。
3. NDIV を起動し、**`設定` ＞ `AIチャット`** で以下のように設定します：
   - **`サービス`**：`その他`
   - **`アドレス`**：`http://127.0.0.1:18080/v1`
   - **`キー`**：`engram-local`（空欄でも可）
   - **`モデル`**：`ndiv_muvluv_ja`（`モデル検索` ボタンからも選択可）
   - **`テスト`** を押して `READY` を確認し、**`保存`** をクリックします。

詳しいオプションやトラブルシューティングは同梱の **[INSTALL_NDIV_JA.md](./templates/INSTALL_NDIV_JA.md)** をご覧ください。

---

## 暫定テスト版（`v0.1.0-beta.1`）フィードバックのお願い

本バージョンは実プレイヤー環境での動作・会話品質を確認するための **暫定テスト版** です。約 `1.1 GB` の極小 `1.7B INT4` モデルを使用しているため、まれに少し素朴・不思議な言い回しが混じることがあります。

試していただいた方は、ぜひ **[Issues（テスト報告フォーム）](https://github.com/rakutuki/ndiv-engram-ai-ja/issues/new/choose)** 等で以下をお知らせいただけると助かります！
1. 動作モード（NPU / Intel GPU / GeForce・Radeon 機の CPU モード）と応答速度の体感
2. ゲームプレイ中の軽さ（FPS 低下やカクつきの有無）
3. ラウンジ会話での立ち絵表情の切り替わり具合
4. 違和感のあったセリフや口調ズレの例

---

## クレジット・ライセンス・非公式免責事項

- ビルドスクリプト・ランチャー構成は Apache-2.0 ライセンスです（[LICENSE](./LICENSE)）。
- 本プロジェクトは『Never Die in Vain』（© 2026 Cigar-Frog Games）の標準カスタム API 接続機能を利用した **非公式・非商用のファン作成データパック** です。Cigar-Frog Games および株式会社 aNCHOR（『マブラヴ』シリーズ権利者）とは一切関係ありません。
- ゲーム本体のプログラム・アセット・第三者製 MOD・および商用原作シナリオの複製テキストは一切含まれていません。
- 本パックの販売・有償配布・寄付募集等の商用利用は一切禁止します。権利者またはゲーム開発者様からの要請があった場合は、速やかに公開を停止・削除いたします。
