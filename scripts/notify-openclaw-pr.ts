import { readFileSync } from "node:fs";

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

type NotificationPayload = {
  event: string;
  repository: string;
  pr: {
    number: number;
    title: string;
    url: string;
    author: string;
    baseBranch: string;
    headBranch: string;
    changedFiles: number;
    ciStatus: string;
  };
  message: string;
};

async function main() {
  const hookUrl = process.env.OPENCLAW_HOOK_URL;
  const hookToken = process.env.OPENCLAW_HOOK_TOKEN;
  const eventPath = process.env.GITHUB_EVENT_PATH;
  const isDryRun = process.env.OPENCLAW_DRY_RUN === "true" || process.argv.includes("--dry-run");

  if (!hookUrl || !hookToken) {
    logSkip("OpenClaw secrets are not configured.");
    return;
  }

  if (!eventPath) {
    throw new Error("GITHUB_EVENT_PATH is not set. Cannot read GitHub pull_request payload.");
  }

  console.log(`[openclaw] reading GitHub event payload: ${eventPath}`);
  const event = JSON.parse(readFileSync(eventPath, "utf8")) as GitHubPullRequestEvent;
  const pr = event.pull_request;

  if (!pr) {
    logSkip("No pull_request payload found.");
    return;
  }

  const repository = event.repository?.full_name ?? "unknown/repository";
  const number = pr.number ?? 0;
  const title = pr.title ?? "(untitled)";
  const url = pr.html_url ?? "";
  const author = pr.user?.login ?? "unknown";
  const baseBranch = pr.base?.ref ?? "unknown";
  const headBranch = pr.head?.ref ?? "unknown";
  const changedFiles = pr.changed_files ?? 0;
  const ciStatus = process.env.CI_STATUS ?? "unknown";

  const message = [
    `${repository} PR Created`,
    `#${number} ${title}`,
    `Author: ${author}`,
    `Branch: ${headBranch} -> ${baseBranch}`,
    `Changed files: ${changedFiles}`,
    `CI: ${ciStatus}`,
    url,
  ].filter(Boolean).join("\n");

  const payload: NotificationPayload = {
    event: "github.pull_request.opened",
    repository,
    pr: {
      number,
      title,
      url,
      author,
      baseBranch,
      headBranch,
      changedFiles,
      ciStatus,
    },
    message,
  };

  logPayloadSummary(payload, isDryRun);

  if (isDryRun) {
    console.log("[openclaw] dry-run enabled. Notification was not sent.");
    console.log(JSON.stringify(redactedPayload(payload), null, 2));
    return;
  }

  console.log("[openclaw] sending notification to configured hook endpoint.");
  const response = await fetch(hookUrl, {
    method: "POST",
    headers: {
      "content-type": "application/json",
      authorization: `Bearer ${hookToken}`,
    },
    body: JSON.stringify(payload),
  });

  if (!response.ok) {
    const body = await response.text();
    throw new Error(
      `OpenClaw notification failed. status=${response.status} body=${truncate(body, 800)}`
    );
  }

  console.log(`[openclaw] notification sent. status=${response.status}`);
}

function logSkip(reason: string) {
  console.log(`[openclaw] skipped: ${reason}`);
}

function logPayloadSummary(payload: NotificationPayload, isDryRun: boolean) {
  console.log("[openclaw] prepared PR notification payload.");
  console.log(`[openclaw] repository=${payload.repository}`);
  console.log(`[openclaw] pr=#${payload.pr.number} title="${payload.pr.title}"`);
  console.log(`[openclaw] author=${payload.pr.author}`);
  console.log(`[openclaw] branch=${payload.pr.headBranch} -> ${payload.pr.baseBranch}`);
  console.log(`[openclaw] changedFiles=${payload.pr.changedFiles}`);
  console.log(`[openclaw] ciStatus=${payload.pr.ciStatus}`);
  console.log(`[openclaw] dryRun=${isDryRun}`);
}

function redactedPayload(payload: NotificationPayload) {
  return {
    ...payload,
    message: payload.message,
  };
}

function truncate(value: string, maxLength: number) {
  if (value.length <= maxLength) {
    return value;
  }

  return `${value.slice(0, maxLength)}...`;
}

main().catch((error) => {
  console.error("[openclaw] notification failed.");
  console.error(error);
  process.exit(1);
});
