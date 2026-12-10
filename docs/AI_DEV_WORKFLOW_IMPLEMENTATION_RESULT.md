# AI Dev Workflow Implementation Result

このファイルは、ChatGPT / Codex / GitHub / OpenClaw を使った半自動開発運用に関する実装結果ログです。
今後、この運用まわりに変更を入れた場合は、末尾の「実装ログ」に日付ごとに追記してください。

## 目的

このリポジトリで、全プロジェクトへ横展開できるAI開発運用テンプレートを先行導入した。

今回の主な目的:

- Codexが作業前に読むべき恒久ルールを用意する
- Codexが実装後に状態更新・実装報告・次タスク候補を残す運用を作る
- GitHub PR作成時にOpenClaw Gatewayへ通知できる土台を作る
- OpenClawからTelegramへ通知する前提のメッセージ構造を整理する
- GitHub上でのapprove / merge操作は自動化しない
- アプリ機能の挙動は変更しない

## 追加したファイル

### ルートドキュメント

- `AGENTS.md`
- `PROJECT_STATE.md`
- `ROADMAP.md`
- `IMPLEMENTATION_REPORT.md`
- `NEXT_TASK_PROPOSAL.md`
- `DECISIONS.md`
- `FOLLOW_UP_ISSUES.md`

### docs

- `docs/AI_DEV_WORKFLOW.md`
- `docs/OPENCLAW_CHATOPS.md`
- `docs/AI_DEV_WORKFLOW_IMPLEMENTATION_RESULT.md`

### GitHub

- `.github/pull_request_template.md`
- `.github/workflows/pr-openclaw-notify.yml`

### scripts

- `scripts/notify-openclaw-pr.ts`

## 各ファイルの役割

### `AGENTS.md`

Codexが作業時に従う恒久ルールを定義した。

主な内容:

- 作業前に読むべきファイル
- アプリ挙動を変更しない条件
- 不明点を推測で確定しないルール
- 実装後に更新するべきドキュメント
- OpenClawは通知専用で、approve / merge は行わない方針

### `PROJECT_STATE.md`

現在のMapAlbumの状態を整理した。

記録した内容:

- 技術スタック
- 実装済み機能
- 主要ファイル構成
- AI開発運用ファイル一覧
- ビルド確認コマンド
- 既知の課題
- 未確認事項

### `ROADMAP.md`

MVPの達成状況と、今後の改善候補を整理した。

主な内容:

- MVPゴール
- 実装済みMVP機能
- MVPの残りハードニング項目
- Post-MVP改善候補
- 明示的にスコープ外の項目

### `IMPLEMENTATION_REPORT.md`

Codexが実装後に更新するための実装報告テンプレートを用意した。

記録する項目:

- Summary
- Scope
- Changed Files
- Verification
- Discovered Requirements
- Needs Human Decision
- Follow-up Issues
- Notes

今回のAI開発運用テンプレート導入分も初回ログとして記録した。

### `NEXT_TASK_PROPOSAL.md`

次に実装すべき候補を3つ記録した。

現在の候補:

1. Add CI Build Workflow
2. Add Unit Tests For Core Pure Logic
3. Full Scan Index Refresh Strategy

### `DECISIONS.md`

人間判断が必要な仕様・運用判断を記録する形式を用意した。

現在の未決事項:

- OpenClaw Gateway Payload Contract
- CI Requirements For PRs
- Full Scan Index Storage Long-Term Direction

### `FOLLOW_UP_ISSUES.md`

Issue化前の追加要件や気づきを記録する形式を用意した。

現在の追加項目:

- Add Dedicated PR Build CI
- Confirm OpenClaw Gateway Contract
- Add Tests For Index And Clustering

### `docs/AI_DEV_WORKFLOW.md`

ChatGPT / Codex / GitHub / OpenClaw の役割分担と標準作業フローを整理した。

主な内容:

- Human / ChatGPT / Codex / GitHub / OpenClaw の役割
- 標準タスクフロー
- Codexの報告形式
- Privacy Rules
- Human Decision Rules
- Follow-up Issue Rules

### `docs/OPENCLAW_CHATOPS.md`

OpenClaw ChatOpsの現在スコープを整理した。

現在の範囲:

- PR作成時の通知のみ
- GitHub approve / merge / release / deploy は対象外

記録した内容:

- 必要なGitHub Secrets
- Workflow
- Payload
- Telegram通知文面
- 未確認事項
- Safety Constraints

### `.github/pull_request_template.md`

PR作成時のテンプレートを追加した。

含めた欄:

- Summary
- Scope
- Out of Scope
- Changed Files
- Test Result
- Discovered Requirements
- Needs Human Decision
- Next Actions

### `.github/workflows/pr-openclaw-notify.yml`

PR作成時にOpenClaw Gatewayへ通知するGitHub Actionsを追加した。

Trigger:

- `pull_request`
- `opened`

Secrets:

- `OPENCLAW_HOOK_URL`
- `OPENCLAW_HOOK_TOKEN`

Workflowの特徴:

- `ubuntu-latest` で実行
- Node.js 20を使用
- `npx --yes tsx scripts/notify-openclaw-pr.ts` を実行
- Secrets未設定時はスクリプト側で安全にスキップ

### `scripts/notify-openclaw-pr.ts`

GitHub PRイベントからOpenClaw通知用Payloadを生成するTypeScriptスクリプトを追加した。

通知に含める情報:

- Repository
- PR番号
- PRタイトル
- PR URL
- 作成者
- base branch
- head branch
- 変更ファイル数
- CI状況
- Telegram向けメッセージ本文

送らない情報:

- diff全文
- ファイル本文
- Secrets
- 写真データ
- 位置情報メタデータ
- Signing情報

## OpenClaw通知仕様

### 想定Payload

```json
{
  "event": "github.pull_request.opened",
  "repository": "owner/repo",
  "pr": {
    "number": 42,
    "title": "Add feature",
    "url": "https://github.com/owner/repo/pull/42",
    "author": "user",
    "baseBranch": "main",
    "headBranch": "feature/example",
    "changedFiles": 8,
    "ciStatus": "pending"
  },
  "message": "owner/repo PR Created\n#42 Add feature\nAuthor: user\nBranch: feature/example -> main\nChanged files: 8\nCI: pending\nhttps://github.com/owner/repo/pull/42"
}
```

### Telegram通知文面例

```text
owner/repo PR Created
#42 Add feature
Author: user
Branch: feature/example -> main
Changed files: 8
CI: pending
https://github.com/owner/repo/pull/42
```

## 確認したこと

### ファイル存在確認

以下の追加ファイルが存在することを確認した。

```sh
find .github scripts -maxdepth 3 -type f -print | sort
ls -1 AGENTS.md PROJECT_STATE.md ROADMAP.md IMPLEMENTATION_REPORT.md NEXT_TASK_PROPOSAL.md DECISIONS.md FOLLOW_UP_ISSUES.md docs/AI_DEV_WORKFLOW.md docs/OPENCLAW_CHATOPS.md
```

### OpenClaw通知スクリプト

Secrets未設定時に安全にスキップすることを確認した。

```sh
npx --yes tsx scripts/notify-openclaw-pr.ts
```

結果:

```text
OpenClaw secrets are not configured. Skipping notification.
```

### 禁止文言チェック

UIや運用ファイルに、iOS写真権限と混同しやすい禁止文言が含まれていないことを確認した。

```sh
rg "<写真権限と混同しやすい禁止文言>" AGENTS.md PROJECT_STATE.md ROADMAP.md IMPLEMENTATION_REPORT.md NEXT_TASK_PROPOSAL.md DECISIONS.md FOLLOW_UP_ISSUES.md docs/AI_DEV_WORKFLOW.md docs/OPENCLAW_CHATOPS.md .github scripts -n
```

結果:

- 該当なし

## 今回実装しなかったこと

- アプリ機能の変更
- GitHub PRのapprove自動化
- GitHub PRのmerge自動化
- OpenClawからのGitHub操作
- Telegram Bot本体の実装
- OpenClaw Gatewayの実装
- CI build workflowの追加
- テストターゲットの追加

## 既知の未確認事項

- OpenClaw Gatewayの正式なPayload Schema
- Telegramの通知先Channel/Chat IDの管理方法
- `OPENCLAW_HOOK_TOKEN` の認証形式
- PR作成時以外の通知が必要かどうか
- CI完了時にも通知するかどうか
- GitHub Actions上で使用するmacOS/Xcodeバージョン

## 今後追記する時の形式

以下の形式で末尾に追記する。

```md
### YYYY-MM-DD - 実装タイトル

#### Summary

- 

#### Changed Files

- 

#### Verification

- 

#### Decisions / Follow-ups

- 
```

## 実装ログ

### 2026-06-24 - AI開発運用テンプレート導入

#### Summary

- ChatGPT / Codex / GitHub / OpenClaw を使った半自動開発運用テンプレートを追加した
- Codex作業ルール、現在状態、Roadmap、実装報告、次タスク候補、意思決定、Follow-up管理のMarkdownを追加した
- PR作成時にOpenClaw Gatewayへ通知するGitHub ActionsとTypeScriptスクリプトを追加した
- PRテンプレートを追加した
- 今回はアプリ機能の挙動を変更していない

#### Changed Files

- `AGENTS.md`
- `PROJECT_STATE.md`
- `ROADMAP.md`
- `IMPLEMENTATION_REPORT.md`
- `NEXT_TASK_PROPOSAL.md`
- `DECISIONS.md`
- `FOLLOW_UP_ISSUES.md`
- `docs/AI_DEV_WORKFLOW.md`
- `docs/OPENCLAW_CHATOPS.md`
- `docs/AI_DEV_WORKFLOW_IMPLEMENTATION_RESULT.md`
- `.github/pull_request_template.md`
- `.github/workflows/pr-openclaw-notify.yml`
- `scripts/notify-openclaw-pr.ts`

#### Verification

- OpenClaw通知スクリプトのSecrets未設定時スキップ動作を確認
- iOS写真権限と混同しやすい禁止文言が含まれていないことを確認
- アプリ機能変更なしのため、iOSビルドは未実行

#### Decisions / Follow-ups

- OpenClaw Gatewayの正式Payload Schemaは未確認
- GitHub Secrets設定担当は未確認
- 次候補としてCI Build Workflow追加を提案済み

### 2026-06-24 - OpenClaw/Telegram通知 Step 1 実運用確認調整

#### Summary

- OpenClaw/Telegram通知の実運用確認に向けた手順を追加した
- GitHub Secrets設定、OpenClaw hook設定、テストPR作成手順を明文化した
- `docs/PR_TELEGRAM_NOTIFICATION.md` を追加し、通知テスト専用のRunbookを用意した
- `scripts/notify-openclaw-pr.ts` にdry-runモードと診断ログを追加した
- GitHub Actionsログで通知成功/スキップ/失敗理由を追いやすくした
- PR triggerの今後追加候補をdocsに記録した
- 今回はアプリ機能の挙動を変更していない

#### Changed Files

- `docs/OPENCLAW_CHATOPS.md`
- `docs/PR_TELEGRAM_NOTIFICATION.md`
- `scripts/notify-openclaw-pr.ts`
- `.github/workflows/pr-openclaw-notify.yml`
- `IMPLEMENTATION_REPORT.md`
- `NEXT_TASK_PROPOSAL.md`
- `PROJECT_STATE.md`
- `docs/AI_DEV_WORKFLOW_IMPLEMENTATION_RESULT.md`

#### Verification

- Secrets未設定時のsafe skipを確認
- ローカルmock PR eventを使ってdry-run動作を確認
- dry-run時にOpenClawへPOSTしないことを確認
- ログにrepository、PR番号、タイトル、author、branch、変更ファイル数、CI状況が出ることを確認

#### Decisions / Follow-ups

- OpenClaw Gatewayの正式Payload Schemaは引き続き未確認
- Telegram通知先routingは引き続き未確認
- PR trigger追加候補として `reopened`, `synchronize`, `ready_for_review`, `closed` を記録
- 次候補としてCI Build Workflow追加を維持
