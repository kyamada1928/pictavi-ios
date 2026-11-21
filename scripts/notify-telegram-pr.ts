// Sends a fixed-template PR notification straight to the Telegram Bot API.
// Runs on Node 24+ without npm dependencies (Node strips the type annotations).
// PR fields from the event payload are treated only as data: they are flattened to one line
// and sent as plain text (no parse_mode), so they cannot change the template or the request.
import { readFileSync } from "node:fs";
import { pathToFileURL } from "node:url";

const TELEGRAM_API_ORIGIN = "https://api.telegram.org";
const BOT_TOKEN_PATTERN = /^\d{5,}:[A-Za-z0-9_-]{30,}$/;
const CHAT_ID_PATTERN = /^(-?\d{1,20}|@[A-Za-z][A-Za-z0-9_]{4,31})$/;
const MAX_FIELD_LENGTH = 200;
const REQUEST_TIMEOUT_MS = 10_000;

type GitHubPullRequestEvent = {
  repository?: {
    full_name?: string;
  };
  pull_request?: {
    number?: number;
    title?: string;
    html_url?: string;
    user?: {
      login?: string;
    };
    base?: {
      ref?: string;
    };
    head?: {
      ref?: string;
    };
    changed_files?: number;
  };
};

export type PullRequestSummary = {
  repository: string;
  number: number;
  title: string;
  url: string;
  author: string;
  baseBranch: string;
  headBranch: string;
  changedFiles: number;
  ciStatus: string;
};

export type FetchLike = (url: string, init: RequestInit) => Promise<{ ok: boolean; status: number }>;

type Logger = Pick<Console, "log" | "error">;

export function summarizeEvent(event: GitHubPullRequestEvent, ciStatus: string): PullRequestSummary | undefined {
  const pr = event.pull_request;
  if (!pr) {
    return undefined;
  }

  return {
    repository: singleLine(event.repository?.full_name, "unknown/repository"),
    number: Number.isInteger(pr.number) ? (pr.number as number) : 0,
    title: singleLine(pr.title, "(untitled)"),
    url: githubUrl(pr.html_url),
    author: singleLine(pr.user?.login, "unknown"),
    baseBranch: singleLine(pr.base?.ref, "unknown"),
    headBranch: singleLine(pr.head?.ref, "unknown"),
    changedFiles: Number.isInteger(pr.changed_files) ? (pr.changed_files as number) : 0,
    ciStatus: singleLine(ciStatus, "unknown"),
  };
}

export function buildMessage(summary: PullRequestSummary): string {
  return [
    `${summary.repository} PR Created`,
    `#${summary.number} ${summary.title}`,
    `Author: ${summary.author}`,
    `Branch: ${summary.headBranch} -> ${summary.baseBranch}`,
    `Changed files: ${summary.changedFiles}`,
    `CI: ${summary.ciStatus}`,
    summary.url,
  ].filter(Boolean).join("\n");
}

export function buildRequest(botToken: string, chatId: string, text: string): { url: string; init: RequestInit } {
  if (!BOT_TOKEN_PATTERN.test(botToken)) {
    throw new ConfigError("TELEGRAM_NOTIFY_BOT_TOKEN has an unexpected format.");
  }
  if (!CHAT_ID_PATTERN.test(chatId)) {
    throw new ConfigError("TELEGRAM_NOTIFY_CHAT_ID has an unexpected format.");
  }

  const url = new URL(`/bot${botToken}/sendMessage`, TELEGRAM_API_ORIGIN);
  if (url.origin !== TELEGRAM_API_ORIGIN) {
    throw new ConfigError("Telegram endpoint resolved outside the fixed HTTPS origin.");
  }

  return {
    url: url.href,
    init: {
      method: "POST",
      headers: { "content-type": "application/json" },
      body: JSON.stringify({
        chat_id: chatId,
        text,
        link_preview_options: { is_disabled: true },
      }),
      redirect: "error",
      signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
    },
  };
}

export async function run(options: {
  env: NodeJS.ProcessEnv;
  argv: string[];
  fetchImpl: FetchLike;
  logger: Logger;
}): Promise<number> {
  const { env, argv, fetchImpl, logger } = options;
  const isDryRun = env.TELEGRAM_NOTIFY_DRY_RUN === "true" || argv.includes("--dry-run");
  const botToken = env.TELEGRAM_NOTIFY_BOT_TOKEN ?? "";
  const chatId = env.TELEGRAM_NOTIFY_CHAT_ID ?? "";

  if (!isDryRun && (!botToken || !chatId)) {
    logger.log("[notify] skipped: Telegram secrets are not configured.");
    return 0;
  }

  const eventPath = env.GITHUB_EVENT_PATH;
  if (!eventPath) {
    logger.error("[notify] failed: GITHUB_EVENT_PATH is not set.");
    return 1;
  }

  let event: GitHubPullRequestEvent;
  try {
    event = JSON.parse(readFileSync(eventPath, "utf8")) as GitHubPullRequestEvent;
  } catch {
    logger.error("[notify] failed: could not read the GitHub event payload.");
    return 1;
  }

  const summary = summarizeEvent(event, env.CI_STATUS ?? "unknown");
  if (!summary) {
    logger.log("[notify] skipped: no pull_request payload found.");
    return 0;
  }

  const text = buildMessage(summary);
  logger.log(`[notify] prepared notification for ${summary.repository}#${summary.number} dryRun=${isDryRun}`);

  if (isDryRun) {
    logger.log(JSON.stringify({ text }, null, 2));
    return 0;
  }

  let request: { url: string; init: RequestInit };
  try {
    request = buildRequest(botToken, chatId, text);
  } catch (error) {
    logger.error(`[notify] failed: ${error instanceof ConfigError ? error.message : "invalid configuration."}`);
    return 1;
  }

  let response: { ok: boolean; status: number };
  try {
    response = await fetchImpl(request.url, request.init);
  } catch (error) {
    // Never log the error object: some runtimes include the request URL, which contains the bot token.
    logger.error(`[notify] failed: request error (${errorCode(error)}).`);
    return 1;
  }

  if (!response.ok) {
    // The response body is intentionally not read or logged.
    logger.error(`[notify] failed: Telegram API returned status=${response.status}.`);
    return 1;
  }

  logger.log(`[notify] notification sent. status=${response.status}`);
  return 0;
}

class ConfigError extends Error {}

function singleLine(value: unknown, fallback: string): string {
  if (typeof value !== "string") {
    return fallback;
  }
  const flattened = value.replace(/[\u0000-\u001f\u007f\u2028\u2029]+/g, " ").trim();
  if (!flattened) {
    return fallback;
  }
  return flattened.length > MAX_FIELD_LENGTH ? `${flattened.slice(0, MAX_FIELD_LENGTH)}...` : flattened;
}

function githubUrl(value: unknown): string {
  if (typeof value !== "string") {
    return "";
  }
  try {
    const url = new URL(value);
    return url.protocol === "https:" && url.hostname === "github.com" ? url.href : "";
  } catch {
    return "";
  }
}

function errorCode(error: unknown): string {
  if (error instanceof Error) {
    const cause = (error as { cause?: { code?: unknown } }).cause;
    if (cause && typeof cause.code === "string" && /^[A-Z_]+$/.test(cause.code)) {
      return cause.code;
    }
    return /^[A-Za-z]+$/.test(error.name) ? error.name : "Error";
  }
  return "unknown";
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  run({ env: process.env, argv: process.argv, fetchImpl: fetch, logger: console }).then((code) => {
    process.exitCode = code;
  });
}
