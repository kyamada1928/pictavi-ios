# OpenClaw ChatOps

## Current Scope

OpenClaw integration is notification-only.
This repository does not implement GitHub approve, merge, release, deploy, or issue mutation through OpenClaw.

Currently implemented event:

- Pull request opened

## Secrets

Configure these GitHub Secrets:

- `OPENCLAW_HOOK_URL`
- `OPENCLAW_HOOK_TOKEN`

The workflow skips notification if either secret is missing.

## Workflow

File:

- `.github/workflows/pr-openclaw-notify.yml`

Trigger:

- `pull_request`
- type: `opened`

Runtime:

- `ubuntu-latest`
- Node.js 20
- `npx --yes tsx scripts/notify-openclaw-pr.ts`

## Step 1: 実運用確認手順

### 1. GitHub Secretsを設定する

Repository Settingsから以下を設定する。

- `OPENCLAW_HOOK_URL`
- `OPENCLAW_HOOK_TOKEN`

注意:

- Secretの値はコード、PR本文、Issue、ログに書かない。
- `OPENCLAW_HOOK_URL` はOpenClaw Gatewayのhook endpointを想定する。
- `OPENCLAW_HOOK_TOKEN` はOpenClaw Gateway側で検証するBearer Tokenを想定する。
- Token形式はOpenClaw Gateway実装に依存するため、正式仕様は未確認。

### 2. OpenClaw Gateway側を設定する

OpenClaw側で以下を確認する。

- GitHub Actionsから到達できるhook endpointがある
- `Authorization: Bearer <token>` を検証できる
- `github.pull_request.opened` eventを受け取れる
- Telegram通知先が設定されている
- diff全文や機密情報を要求しない

### 3. テストPRを作成する

1. 任意の小さなドキュメント変更ブランチを作る
2. PRを作成する
3. GitHub Actionsの `Notify OpenClaw On PR Created` workflowを確認する
4. Workflow logに以下が出ることを確認する
   - `[openclaw] reading GitHub event payload`
   - `[openclaw] prepared PR notification payload`
   - `[openclaw] sending notification to configured hook endpoint`
   - `[openclaw] notification sent. status=...`
5. TelegramにPR通知が届くことを確認する

### 4. Secrets未設定時の確認

Secretsが未設定の場合、Workflowは失敗させず以下のログで終了する。

```text
[openclaw] skipped: OpenClaw secrets are not configured.
```

これは安全なスキップであり、PR通知は送信されない。

## ローカルdry-run

OpenClawへPOSTせず、GitHub PR event payloadから通知内容だけを確認する場合:

```sh
OPENCLAW_DRY_RUN=true \
GITHUB_EVENT_PATH=/path/to/pull_request_event.json \
npx --yes tsx scripts/notify-openclaw-pr.ts
```

または:

```sh
GITHUB_EVENT_PATH=/path/to/pull_request_event.json \
npx --yes tsx scripts/notify-openclaw-pr.ts --dry-run
```

事前にローカルshellで `OPENCLAW_HOOK_URL` と `OPENCLAW_HOOK_TOKEN` を設定してから実行する。
値そのものはドキュメント、PR、Issue、ログに書かない。

dry-runでは以下を確認できる。

- repository
- PR番号
- PRタイトル
- author
- base/head branch
- changed file count
- CI status
- Telegram向けmessage

Token値は出力しない。

## 失敗時の切り分け

### Secrets未設定

ログ:

```text
[openclaw] skipped: OpenClaw secrets are not configured.
```

確認すること:

- `OPENCLAW_HOOK_URL` がGitHub Secretsにあるか
- `OPENCLAW_HOOK_TOKEN` がGitHub Secretsにあるか
- Environment secretではなくRepository secretとして参照できるか

### GitHub event payloadがない

ログ:

```text
GITHUB_EVENT_PATH is not set. Cannot read GitHub pull_request payload.
```

確認すること:

- GitHub Actions上で実行されているか
- `pull_request` eventで起動しているか
- ローカル実行時は `GITHUB_EVENT_PATH` を指定しているか

### OpenClawがHTTPエラーを返す

ログ:

```text
OpenClaw notification failed. status=...
```

確認すること:

- Hook URLが正しいか
- TokenがOpenClaw側と一致しているか
- OpenClaw GatewayがGitHub Actionsから到達できるか
- OpenClaw側が期待するpayload schemaと一致しているか

### Telegramに届かない

GitHub Actionsが成功している場合、OpenClaw以降を確認する。

- OpenClaw Gatewayの受信ログ
- Telegram Bot token設定
- Telegram chat/channel routing
- Telegram側のBot権限
- OpenClaw内の通知テンプレート

## Payload

The script posts JSON to the OpenClaw Gateway hook endpoint.

Payload fields:

- `event`
- `repository`
- `pr.number`
- `pr.title`
- `pr.url`
- `pr.author`
- `pr.baseBranch`
- `pr.headBranch`
- `pr.changedFiles`
- `pr.ciStatus`
- `message`

The payload intentionally excludes:

- Full diff
- File contents
- Secrets
- Photo metadata
- Signing information

## Telegram Message Shape

Example message:

```text
MapAlbum PR Created
#42 Add photo clustering
Author: k-yamada
Branch: feature/cluster -> main
Changed files: 8
CI: pending
https://github.com/owner/repo/pull/42
```

## Open Questions

- OpenClaw Gateway final schema: 未確認
- Telegram channel routing rule: 未確認
- Whether CI completion should send a second notification: 未確認
- Whether reopened/synchronized PRs should notify: 未確認

## 今後追加を検討するPull Request Trigger

現在:

- `opened`

候補:

- `reopened`
  - PRを再開した時に通知する
- `synchronize`
  - PRへ追加pushされた時に通知する
  - 通知量が増えやすいため、導入前に人間判断が必要
- `ready_for_review`
  - Draft PRがレビュー可能になった時に通知する
- `closed`
  - merge/close時の通知
  - merge通知は便利だが、今回のStep 1では未実装

現時点ではPR作成時の通知に限定する。

## Safety Constraints

- Do not use `pull_request_target` unless a human explicitly reviews the security implications.
- Do not send diff text.
- Do not send secrets in payload or logs.
- Do not add approve/merge actions without explicit human approval.
