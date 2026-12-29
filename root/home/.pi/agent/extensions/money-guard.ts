/**
 * Money Guard Extension (dual pool + subagent rerouting)
 *
 * Makes BOTH subscription pools visible at session start: ollama
 * dollars and OpenCode Go meters. When the ollama pool is dry and a
 * Go key exists, the session model spills to opencode-go/glm-5.3
 * automatically -- the Go meter's "rate-limited" is soft (observed
 * serving at 100% used), a dry ollama pool is a hard 429, so the
 * session is strictly better off on the soft tier.
 *
 * Children get the same guarantee at the launch boundary: the
 * subagent tools fire tool_call before execution, and this guard
 * rewrites any launch riding the dry ollama pool (explicitly or by
 * the unset default) to the same tier the session spilled to -- or,
 * with every cloud pool out, to the local ollama coder. An agent
 * that delegates must never die on a meter (DEB-16). The policy
 * lives in ./lib/pool-tier.mjs, tested without pi.
 *
 * Storage: reads keys from ~/.pi/agent/auth.json (ollama-cloud,
 * opencode-go). Endpoints: ollama /api/balance + /api/usage,
 * https://opencode.ai/inference/go/v1/usage, and the local ollama
 * daemon's /api/tags for the fallback tier's inventory.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { isToolCallEventType } from "@earendil-works/pi-coding-agent";
import * as fs from "node:fs";
import * as path from "node:path";
import * as os from "node:os";
import { resolveChildrenTier, rerouteSubagentInput } from "./lib/pool-tier.mjs";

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

interface TagsResponse {
  models?: Array<{ name?: string }>;
}

const AUTH_FILE = path.join(os.homedir(), ".pi", "agent", "auth.json");
const GO_USAGE_URL = "https://opencode.ai/inference/go/v1/usage";
const LOCAL_TAGS_URL = "http://localhost:11434/api/tags";

function readKey(provider: string): string | null {
  try {
    const data = JSON.parse(fs.readFileSync(AUTH_FILE, "utf-8"));
    const key = data?.[provider]?.key;
    return typeof key === "string" && key.length > 0 ? key : null;
  } catch {
    return null;
  }
}

async function fetchJson<T>(url: string, key: string | null): Promise<T | null> {
  try {
    const headers = key ? { Authorization: "Bearer " + key } : undefined;
    const res = await fetch(url, { headers, signal: AbortSignal.timeout(8000) });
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
  goKey: boolean;
  localModels: string[] | null;
}

async function readPools(): Promise<Pools | null> {
  const ollamaKey = readKey("ollama-cloud");
  if (!ollamaKey) return null;

  const [balance, usage, localTags] = await Promise.all([
    fetchJson<BalanceResponse>("https://ollama.com/api/balance", ollamaKey),
    fetchJson<UsageResponse>("https://ollama.com/api/usage?range=7d", ollamaKey),
    fetchJson<TagsResponse>(LOCAL_TAGS_URL, null),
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
    goKey,
    localModels: localTags?.models?.map((m) => m.name ?? "").filter(Boolean) ?? null,
  };
}

export default function (pi: ExtensionAPI) {
  let cached: Pools | null = null;

  const ollamaDry = (pools: Pools) => pools.ollamaRemaining <= 0;

  // Spill early: if the default ollama model's pool is dry, move the
  // session to opencode-go before the first request pays for a 429.
  // The go key existing is the gate, not the meter's status: "rate-
  // limited" is soft (observed serving at 100% used, 2026-12-28),
  // while a dry ollama pool is a hard 429 -- the session is strictly
  // better off on the soft tier. An explicitly chosen non-ollama
  // provider is never overridden.
  pi.on("session_start", async (_event, ctx) => {
    cached = await readPools();
    if (!cached) return;

    if ((ctx.model?.provider ?? "") !== "ollama-cloud" || !ollamaDry(cached)) return;
    if (!cached.goKey) return;

    const model = ctx.modelRegistry?.find("opencode-go", "glm-5.3");
    if (!model) return;
    const ok = await pi.setModel(model);
    if (!ok) return;
    pi.setThinkingLevel("high");
    if (ctx.hasUI) {
      const meter = cached.goMonthly?.status ?? "unknown";
      ctx.ui.notify(
        `Ollama pool dry: session moved to opencode-go/glm-5.3 (go meter: ${meter})`,
        "warning"
      );
    }
  });

  // Children never die on the dry pool: the subagent tools' launches
  // are rewritten at tool_call, before execution. Covers the single
  // and batch forms of both `subagent` (agent-issued) and
  // `subagent_launch` (workflow-issued) -- and background children,
  // whose detached runner loads this extension fresh.
  pi.on("tool_call", async (event, ctx) => {
    if (
      !isToolCallEventType("subagent", event)
      && !isToolCallEventType("subagent_launch", event)
    ) {
      return;
    }
    if (!cached) {
      cached = await readPools();
    }
    if (!cached || !ollamaDry(cached)) return;

    const tier = resolveChildrenTier({
      ollamaDry: true,
      goKey: cached.goKey,
      localModels: cached.localModels,
    });
    if (!tier) return;

    const rerouted = rerouteSubagentInput(
      event.input as { model?: string; tasks?: Array<{ model?: string }> },
      tier,
      true
    );
    if (rerouted > 0 && ctx.hasUI) {
      ctx.ui.notify(
        `money-guard: ${rerouted} child launch(es) rerouted to ${tier} (ollama pool dry)`,
        "warning"
      );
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
    if (ollamaDry(cached)) {
      const tier = resolveChildrenTier({
        ollamaDry: true,
        goKey: cached.goKey,
        localModels: cached.localModels,
      });
      if (tier) {
        lines.push(
          `Ollama pool DRY: this session runs on opencode-go/glm-5.3, and child launches are rerouted to ${tier} automatically.`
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
