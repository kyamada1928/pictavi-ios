# PR Telegram Notification

## 目的

PR作成時にGitHub ActionsからOpenClaw Gatewayへ通知し、OpenClaw経由でTelegramへPR通知を送る実運用確認手順をまとめる。

このリポジトリでは通知のみを扱う。
GitHub PRのapprove、merge、close、label変更などの操作は行わない。

## 事前準備

### GitHub Secrets

以下をRepository Secretsに設定する。

- `OPENCLAW_HOOK_URL`
- `OPENCLAW_HOOK_TOKEN`

注意:

- Secret値はコードやドキュメントに書かない。
- PR本文やIssueにも書かない。
- GitHub ActionsログにTokenを出さない。

### OpenClaw Gateway

OpenClaw Gateway側で確認する項目:

- Hook endpointが公開されている
- GitHub Actionsから到達できる
- Bearer Tokenを検証できる
- `github.pull_request.opened` を処理できる
- Telegram通知先が設定されている

### Telegram

Telegram側で確認する項目:

- Botが通知先chat/channelへ投稿できる
- OpenClawが正しい通知先へroutingできる
- 通知先メンバーがPR通知を受け取れる

## テストPR作成手順

1. テスト用ブランチを作る
2. 小さなドキュメント変更をcommitする
3. GitHub上でPRを作成する
4. Actionsタブで `Notify OpenClaw On PR Created` を開く
5. `Send PR notification` stepのログを確認する
6. Telegram通知が届くか確認する

期待するActionsログ:

```text
[openclaw] reading GitHub event payload: ...
[openclaw] prepared PR notification payload.
[openclaw] repository=...
[openclaw] pr=#... title="..."
[openclaw] author=...
[openclaw] branch=... -> ...
[openclaw] changedFiles=...
[openclaw] ciStatus=pending
[openclaw] dryRun=false
[openclaw] sending notification to configured hook endpoint.
[openclaw] notification sent. status=...
```

## Telegram通知文面

想定:

```text
owner/repo PR Created
#42 Add feature
Author: user
Branch: feature/example -> main
Changed files: 8
CI: pending
https://github.com/owner/repo/pull/42
```

## ローカルdry-run手順

OpenClawやTelegramへ送らず、通知Payloadだけを確認する。

1. GitHub pull_request event相当のJSONを用意する
2. `GITHUB_EVENT_PATH` にそのJSONのpathを指定する
3. `OPENCLAW_DRY_RUN=true` を付けて実行する

例:

```sh
OPENCLAW_DRY_RUN=true \
GITHUB_EVENT_PATH=/path/to/pull_request_event.json \
npx --yes tsx scripts/notify-openclaw-pr.ts
```

dry-run時はOpenClawへPOSTしない。
事前にローカルshellで `OPENCLAW_HOOK_URL` と `OPENCLAW_HOOK_TOKEN` を設定してから実行する。
Secret値そのものはドキュメント、PR、Issue、ログに書かない。

## 失敗時チェックリスト

### Actionsが起動しない

- PRのevent typeが `opened` か
- Workflow fileがdefault branchに存在するか
- GitHub ActionsがRepositoryで有効か

### Secrets未設定でスキップする

ログ:

```text
[openclaw] skipped: OpenClaw secrets are not configured.
```

対応:

- `OPENCLAW_HOOK_URL` を設定する
- `OPENCLAW_HOOK_TOKEN` を設定する
- Repository Secretsとして設定されているか確認する

### HTTPエラーになる

対応:

- Hook URLを確認する
- Tokenを確認する
- OpenClaw Gatewayの受信ログを確認する
- Payload schemaの差分を確認する

### Actionsは成功するがTelegramに届かない

対応:

- OpenClaw GatewayがTelegramへroutingしているか確認する
- Telegram Botが通知先へ投稿できるか確認する
- Chat ID / Channel IDが正しいか確認する
- Telegram側でBotがブロックされていないか確認する

## 今後追加する可能性のある通知

現時点の実装:

- PR opened

候補:

- PR reopened
- PR ready_for_review
- PR synchronize
- PR closed
- CI completed

これらは通知量と運用負荷が増えるため、追加前に人間判断を行う。
