# PR Telegram Notification

## 目的

PR作成時にGitHub ActionsからTelegram Bot APIへ固定テンプレートの通知を直接送る。

このリポジトリでは通知のみを扱う。
GitHub PRのapprove、merge、close、label変更などの操作は行わない。

## 構成（2026-11-21）

| 項目 | 内容 |
| --- | --- |
| Workflow | `.github/workflows/pr-telegram-notify.yml` |
| Trigger | `pull_request_target` / `opened`（PR 作成時のみ） |
| 実行するコード | default branch の `scripts/notify-telegram-pr.ts` だけ（PR の head は checkout しない） |
| Runtime | Node.js 24.22.3（npm 依存なし。`npx` / `tsx` は使わない） |
| `GITHUB_TOKEN` | `contents: read` のみ。checkout は `persist-credentials: false` |
| 送信先 | `https://api.telegram.org` 固定（`sendMessage`、`parse_mode` なし、リダイレクト不可） |
| Actions | 公式リポジトリの完全なコミット SHA に固定（コメントにタグを併記） |

この構成にしている理由:

- `pull_request` で PR のコードを checkout して実行すると、同一リポジトリのブランチからの PR では、PR が書き換えたスクリプトや未固定の依存が Secret を読める。
- OpenClaw の hook（`/hooks/wake` / `/hooks/agent` / mappings）はいずれもツールを使えるエージェントを起動するため、PR のタイトルなど外部の入力が exec 可能なエージェントへ届く。PR 通知は OpenClaw を経由しない。

## GitHub Secrets

Repository Secrets に設定する。

- `TELEGRAM_NOTIFY_BOT_TOKEN`: 通知専用の Telegram Bot のトークン。OpenClaw が使っている Bot のトークンは使い回さない
  （GitHub 側から漏れた場合に、OpenClaw の受信メッセージ取得や Bot のなりすましに使えるため）。
- `TELEGRAM_NOTIFY_CHAT_ID`: 通知先の chat ID（これまで PR 通知を受け取っていた Telegram の宛先）。

注意:

- Secret 値はコード、ドキュメント、PR 本文、Issue、ログに書かない。
- Secret は `Send PR notification` step の `env` にだけ渡す。job 全体の `env` や他の Action には渡さない。
- OpenClaw の hook URL / token は使わない。

## Telegram通知文面

固定テンプレート。

```text
owner/repo PR Created
#42 Add feature
Author: user
Branch: feature/example -> main
Changed files: 8
CI: pending
https://github.com/owner/repo/pull/42
```

PR のタイトルやブランチ名に含まれる改行・制御文字は空白に置き換え、各値は 200 文字で切る。
これにより、タイトルに `Author: ...` のような行を混ぜてテンプレートを偽装することはできない。

## テスト

```sh
node --test 'scripts/*.test.ts'
```

Node.js 24 以上が必要（型注釈は Node が取り除く）。テストはネットワークへ送信しない。確認している内容:

- 通常の PR で上記テンプレートどおりの文面が生成される
- 引用符、`$(...)`、バッククォート、改行を含むタイトルやブランチ名が文字列として扱われる
- 送信先が `https://api.telegram.org` 以外にならない（トークン・chat ID の形式検証）
- 送信失敗時（HTTP エラー・ネットワークエラー）のログにトークンとレスポンス本文が出ない
- Secret 未設定時は送信せずにスキップする

## ローカルdry-run手順

Telegram へ送らず、通知文面だけを確認する。Secret は不要。

```sh
GITHUB_EVENT_PATH=/path/to/pull_request_event.json \
node scripts/notify-telegram-pr.ts --dry-run
```

## 期待するActionsログ

```text
[notify] prepared notification for owner/repo#42 dryRun=false
[notify] notification sent. status=200
```

失敗時は `status=<HTTPステータス>` または `request error (<エラーコード>)` だけを出す。

## 失敗時チェックリスト

### Actionsが起動しない

- PRのevent typeが `opened` か
- Workflow fileが default branch に存在するか（`pull_request_target` は default branch 側の定義を使う）
- GitHub ActionsがRepositoryで有効か

### Secrets未設定でスキップする

ログ: `[notify] skipped: Telegram secrets are not configured.`

- `TELEGRAM_NOTIFY_BOT_TOKEN` と `TELEGRAM_NOTIFY_CHAT_ID` を Repository Secrets に設定する

### HTTPエラーになる

- 401: Bot トークンが無効
- 400 / 403: chat ID が違う、または Bot が通知先に参加していない・ブロックされている

## 運用上の注意

- このワークフローに PR の head を checkout する step や、PR の値を `run:` に `${{ }}` で展開する step を追加しない。
- テストやビルドなど PR のコードを実行する処理は、Secret を渡さない別の `pull_request` ワークフローに置く。
- Action を更新するときは、公式リポジトリでタグとコミット SHA の対応を確認してから SHA を差し替える。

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
