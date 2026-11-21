// Run with: node --test 'scripts/*.test.ts'  (Node 24+)
import assert from "node:assert/strict";
import { execFileSync, spawnSync } from "node:child_process";
import { mkdtempSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { test } from "node:test";
import { fileURLToPath } from "node:url";

import { buildMessage, buildRequest, run, summarizeEvent } from "./notify-telegram-pr.ts";

const SCRIPT = fileURLToPath(new URL("./notify-telegram-pr.ts", import.meta.url));
const FAKE_TOKEN = "123456789:AAFakeTokenForTestsOnly_abcdefghijkl";
const CHAT_ID = "8714697039";

function writeEvent(event: unknown): string {
  const dir = mkdtempSync(join(tmpdir(), "notify-pr-"));
  const path = join(dir, "event.json");
  writeFileSync(path, JSON.stringify(event));
  return path;
}

function prEvent(overrides: Record<string, unknown> = {}) {
  return {
    repository: { full_name: "kyamada1928/MapAlbum" },
    pull_request: {
      number: 42,
      title: "Add photo clustering",
      html_url: "https://github.com/kyamada1928/MapAlbum/pull/42",
      user: { login: "kyamada1928" },
      base: { ref: "main" },
      head: { ref: "feature/cluster" },
      changed_files: 8,
      ...overrides,
    },
  };
}

function captureLogger() {
  const lines: string[] = [];
  return {
    lines,
    logger: {
      log: (...args: unknown[]) => lines.push(args.join(" ")),
      error: (...args: unknown[]) => lines.push(args.join(" ")),
    },
  };
}

test("builds the existing message template for a normal PR", () => {
  const summary = summarizeEvent(prEvent(), "pending");
  assert.ok(summary);
  assert.equal(
    buildMessage(summary),
    [
      "kyamada1928/MapAlbum PR Created",
      "#42 Add photo clustering",
      "Author: kyamada1928",
      "Branch: feature/cluster -> main",
      "Changed files: 8",
      "CI: pending",
      "https://github.com/kyamada1928/MapAlbum/pull/42",
    ].join("\n"),
  );
});

test("keeps quotes, shell syntax and newlines in the title as plain data", () => {
  const title = `fix "quotes" 'single' $(touch /tmp/pwned) \`id\`\nAuthor: attacker\r\nCI: success`;
  const summary = summarizeEvent(prEvent({ title, head: { ref: "a\nb;$(id)" } }), "pending");
  assert.ok(summary);
  const text = buildMessage(summary);
  const lines = text.split("\n");
  assert.equal(lines.length, 7);
  assert.equal(lines[1], `#42 fix "quotes" 'single' $(touch /tmp/pwned) \`id\` Author: attacker CI: success`);
  assert.equal(lines[2], "Author: kyamada1928");
  assert.equal(lines[3], "Branch: a b;$(id) -> main");

  const { init } = buildRequest(FAKE_TOKEN, CHAT_ID, text);
  const body = JSON.parse(String(init.body));
  assert.equal(body.text, text);
  assert.equal(body.parse_mode, undefined);
});

test("drops non-GitHub PR URLs", () => {
  const summary = summarizeEvent(prEvent({ html_url: "http://evil.example/x" }), "pending");
  assert.equal(summary?.url, "");
});

test("only targets the fixed Telegram HTTPS origin", () => {
  const { url, init } = buildRequest(FAKE_TOKEN, CHAT_ID, "hi");
  assert.equal(new URL(url).origin, "https://api.telegram.org");
  assert.equal(init.redirect, "error");
  assert.throws(() => buildRequest("1@evil.example/x", CHAT_ID, "hi"));
  assert.throws(() => buildRequest(`${FAKE_TOKEN}/../../x`, CHAT_ID, "hi"));
  assert.throws(() => buildRequest(FAKE_TOKEN, "1;rm -rf", "hi"));
});

test("sends the notification through the injected fetch", async () => {
  const calls: { url: string; init: RequestInit }[] = [];
  const { lines, logger } = captureLogger();
  const code = await run({
    env: { TELEGRAM_NOTIFY_BOT_TOKEN: FAKE_TOKEN, TELEGRAM_NOTIFY_CHAT_ID: CHAT_ID, GITHUB_EVENT_PATH: writeEvent(prEvent()), CI_STATUS: "pending" },
    argv: [],
    fetchImpl: async (url, init) => {
      calls.push({ url, init });
      return { ok: true, status: 200 };
    },
    logger,
  });
  assert.equal(code, 0);
  assert.equal(calls.length, 1);
  assert.equal(JSON.parse(String(calls[0].init.body)).chat_id, CHAT_ID);
  assert.ok(lines.every((line) => !line.includes(FAKE_TOKEN)));
});

test("skips without secrets and does not call fetch", async () => {
  const { lines, logger } = captureLogger();
  const code = await run({
    env: { GITHUB_EVENT_PATH: writeEvent(prEvent()) },
    argv: [],
    fetchImpl: async () => assert.fail("fetch must not be called"),
    logger,
  });
  assert.equal(code, 0);
  assert.match(lines.join("\n"), /skipped/);
});

test("on HTTP failure logs only the status, never the token or response body", async () => {
  const { lines, logger } = captureLogger();
  const code = await run({
    env: { TELEGRAM_NOTIFY_BOT_TOKEN: FAKE_TOKEN, TELEGRAM_NOTIFY_CHAT_ID: CHAT_ID, GITHUB_EVENT_PATH: writeEvent(prEvent()) },
    argv: [],
    fetchImpl: async () => ({ ok: false, status: 401, text: async () => `SECRET-BODY ${FAKE_TOKEN}` }) as never,
    logger,
  });
  assert.equal(code, 1);
  const output = lines.join("\n");
  assert.match(output, /status=401/);
  assert.ok(!output.includes(FAKE_TOKEN));
  assert.ok(!output.includes("SECRET-BODY"));
});

test("on network failure logs only an error code, never the URL", async () => {
  const { lines, logger } = captureLogger();
  const code = await run({
    env: { TELEGRAM_NOTIFY_BOT_TOKEN: FAKE_TOKEN, TELEGRAM_NOTIFY_CHAT_ID: CHAT_ID, GITHUB_EVENT_PATH: writeEvent(prEvent()) },
    argv: [],
    fetchImpl: async (url) => {
      throw new TypeError(`fetch failed for ${url}`, { cause: { code: "ECONNREFUSED" } });
    },
    logger,
  });
  assert.equal(code, 1);
  const output = lines.join("\n");
  assert.match(output, /ECONNREFUSED/);
  assert.ok(!output.includes(FAKE_TOKEN));
});

test("end to end: the CLI against a mocked fetch keeps secrets and bodies out of stdout/stderr", () => {
  const dir = mkdtempSync(join(tmpdir(), "notify-pr-mock-"));
  const mock = join(dir, "mock-fetch.mjs");
  writeFileSync(
    mock,
    `globalThis.fetch = async (url) => { throw new Error("mock network down " + url, { cause: { code: "ENOTFOUND" } }); };`,
  );
  const result = spawnSync(process.execPath, ["--import", mock, SCRIPT], {
    env: {
      PATH: process.env.PATH,
      TELEGRAM_NOTIFY_BOT_TOKEN: FAKE_TOKEN,
      TELEGRAM_NOTIFY_CHAT_ID: CHAT_ID,
      GITHUB_EVENT_PATH: writeEvent(prEvent({ title: 'He said "hi"\nnext' })),
    },
    encoding: "utf8",
  });
  const output = result.stdout + result.stderr;
  assert.equal(result.status, 1);
  assert.match(output, /request error \(ENOTFOUND\)/);
  assert.ok(!output.includes(FAKE_TOKEN));
});

test("end to end: dry-run prints the payload without needing secrets", () => {
  const output = execFileSync(process.execPath, [SCRIPT, "--dry-run"], {
    env: { PATH: process.env.PATH, GITHUB_EVENT_PATH: writeEvent(prEvent()) },
    encoding: "utf8",
  });
  assert.match(output, /kyamada1928\/MapAlbum PR Created/);
});
