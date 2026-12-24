/**
 * Money Guard Extension (dual pool)
 *
 * Makes BOTH subscription pools visible at session start: ollama
 * dollars and OpenCode Go meters. When the ollama pool is dry and
 * OpenCode Go's monthly meter still says ok, the session model spills
 * to opencode-go/glm-5.3 automatically -- pi keeps working through the
 * second tank instead of stalling.
 *
 * Storage: reads keys from ~/.pi/agent/auth.json (ollama-cloud,
 * opencode-go). Endpoints: ollama /api/balance + /api/usage, and
 * https://opencode.ai/inference/go/v1/usage.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import * as fs from "node:fs";
import * as path from "node:path";
import * as os from "node:os";

interface BalanceResponse {
  included?: { balance_usd?: number; allowance_usd?: number; period?: { until?: string } };
  purchased?: { balance_usd?: number };
}

interface UsageResponse {
  totals?: { usage_usd?: number };
}

interface GoMeter {
  status?: string;
  percent?: number;
  resetsAt?: string;
}

interface GoUsageResponse {
  usage?: { rolling?: GoMeter; weekly?: GoMeter; monthly?: GoMeter };
}

const AUTH_FILE = path.join(os.homedir(), ".pi", "agent", "auth.json");
const GO_USAGE_URL = "https://opencode.ai/inference/go/v1/usage";

function readKey(provider: string): string | null {
  try {
    const data = JSON.parse(fs.readFileSync(AUTH_FILE, "utf-8"));
    const key = data?.[provider]?.key;
    return typeof key === "string" && key.length > 0 ? key : null;
  } catch {
    return null;
  }
}

async function fetchJson<T>(url: string, key: string): Promise<T | null> {
  try {
    const res = await fetch(url, {
      headers: { Authorization: "Bearer " + key },
      signal: AbortSignal.timeout(8000),
    });
    if (!res.ok) return null;
    return (await res.json()) as T;
  } catch {
    return null;
  }
}

function dayStamp(date: Date): string {
  return date.toISOString().split("T")[0];
}

interface Pools {
  ollamaRemaining: number;
  ollamaAllowance: number;
  ollamaPeriodEnd: string;
  burn7d: number;
  goMonthly?: GoMeter;
  goWeekly?: GoMeter;
}

async function readPools(): Promise<Pools | null> {
  const ollamaKey = readKey("ollama-cloud");
  if (!ollamaKey) return null;

  const [balance, usage] = await Promise.all([
    fetchJson<BalanceResponse>("https://ollama.com/api/balance", ollamaKey),
    fetchJson<UsageResponse>("https://ollama.com/api/usage?range=7d", ollamaKey),
  ]);
  if (!balance) return null;

  const goKey = readKey("opencode-go");
  const goUsage = goKey
    ? await fetchJson<GoUsageResponse>(GO_USAGE_URL, goKey)
    : null;

  return {
    ollamaRemaining:
      (balance.included?.balance_usd ?? 0) + (balance.purchased?.balance_usd ?? 0),
    ollamaAllowance: balance.included?.allowance_usd ?? 0,
    ollamaPeriodEnd: balance.included?.period?.until ?? "",
    burn7d: usage?.totals?.usage_usd ?? 0,
    goMonthly: goUsage?.usage?.monthly,
    goWeekly: goUsage?.usage?.weekly,
  };
}

export default function (pi: ExtensionAPI) {
  let cached: Pools | null = null;

  // Spill early: if the default ollama model's pool is dry and the Go
  // monthly meter is ok, move the session to opencode-go before the
  // first request pays for a 429. An explicitly chosen provider is
  // never overridden.
  pi.on("session_start", async (_event, ctx) => {
    cached = await readPools();
    if (!cached) return;

    if ((ctx.model?.provider ?? "") !== "ollama-cloud" || cached.ollamaRemaining > 0) return;
    if (cached.goMonthly?.status !== "ok") return;

    const model = ctx.modelRegistry?.find("opencode-go", "glm-5.3");
    if (!model) return;
    const ok = await pi.setModel(model);
    if (!ok) return;
    pi.setThinkingLevel("high");
    if (ctx.hasUI) {
      ctx.ui.notify("Ollama pool dry: session moved to opencode-go/glm-5.3", "warning");
    }
  });

  pi.on("before_agent_start", async (_event, ctx) => {
    if (!cached) {
      cached = await readPools();
    }
    if (!cached) return; // offline or auth changed: stay silent, cost nothing

    const lines: string[] = [
      `Ollama credits: $${cached.ollamaRemaining.toFixed(2)} of $${cached.ollamaAllowance.toFixed(0)} remaining this period (reset ${dayStamp(new Date(cached.ollamaPeriodEnd || Date.now()))}).`,
    ];
    const dailyBurn = cached.burn7d / 7;
    if (dailyBurn > 0) {
      lines.push(
        `Recent burn: $${cached.burn7d.toFixed(2)} over 7 days (~$${dailyBurn.toFixed(2)}/day); at this rate the remaining credits last ~${Math.max(0, Math.ceil(cached.ollamaRemaining / dailyBurn))} day(s).`
      );
    } else {
      lines.push("Recent burn: none in the last 7 days.");
    }
    if (cached.goMonthly) {
      const pct = cached.goMonthly.percent ?? 0;
      const reset = cached.goMonthly.resetsAt
        ? dayStamp(new Date(cached.goMonthly.resetsAt))
        : "unknown";
      lines.push(
        `OpenCode Go: monthly ${pct}% used (resets ${reset}), status ${cached.goMonthly.status ?? "?"}.`
      );
    }
    if (cached.ollamaRemaining <= 0) {
      if (cached.goMonthly?.status === "ok") {
        lines.push(
          "Ollama pool DRY: this session runs on opencode-go/glm-5.3 -- launch children with model opencode-go/glm-5.3 as well."
        );
      } else {
        lines.push(
          "Both pools tight or dry: keep sessions minimal until a meter resets."
        );
      }
    }

    const lowMark = cached.ollamaRemaining <= 5 ? "LOW " : "";
    const goPct = cached.goMonthly ? ` | oc-go ${cached.goMonthly.percent ?? "?"}%/mo` : "";
    const footer = `${lowMark}credits $${cached.ollamaRemaining.toFixed(2)}/${cached.ollamaAllowance.toFixed(0)} | burn ~$${dailyBurn.toFixed(2)}/day${goPct}`;
    if (ctx.hasUI) {
      ctx.ui.setStatus("money-guard", ctx.ui.theme.fg("dim", footer));
    }

    return {
      message: {
        customType: "money-guard",
        content: "\n## Ollama spend\n" + lines.map((l) => "- " + l).join("\n") + "\n",
        display: false,
      },
    };
  });
}
