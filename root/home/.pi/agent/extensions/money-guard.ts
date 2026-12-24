/**
 * Money Guard Extension
 *
 * Makes ollama-cloud spend visible: at session start it reads the
 * account balance and recent burn from the usage API and injects one
 * compact line into context, plus a footer status. A month that would
 * run dry shows itself before it does.
 *
 * Storage: reads the key from ~/.pi/agent/auth.json (ollama-cloud).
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

const AUTH_FILE = path.join(os.homedir(), ".pi", "agent", "auth.json");

function readKey(): string | null {
  try {
    const data = JSON.parse(fs.readFileSync(AUTH_FILE, "utf-8"));
    const key = data?.["ollama-cloud"]?.key;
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

export default function (pi: ExtensionAPI) {
  pi.on("before_agent_start", async (_event, ctx) => {
    const key = readKey();
    if (!key) return;

    const [balance, usage] = await Promise.all([
      fetchJson<BalanceResponse>("https://ollama.com/api/balance", key),
      fetchJson<UsageResponse>("https://ollama.com/api/usage?range=7d", key),
    ]);
    if (!balance) return; // offline or auth changed: stay silent, cost nothing

    const remaining =
      (balance.included?.balance_usd ?? 0) + (balance.purchased?.balance_usd ?? 0);
    const allowance = balance.included?.allowance_usd ?? 0;
    const burn7d = usage?.totals?.usage_usd ?? 0;
    const dailyBurn = burn7d / 7;

    const lines: string[] = [
      `Ollama credits: $${remaining.toFixed(2)} of $${allowance.toFixed(0)} remaining this period (reset ${dayStamp(new Date(balance.included?.period?.until ?? Date.now()))}).`,
    ];
    if (dailyBurn > 0) {
      lines.push(
        `Recent burn: $${burn7d.toFixed(2)} over 7 days (~$${dailyBurn.toFixed(2)}/day); at this rate the remaining credits last ~${Math.max(0, Math.ceil(remaining / dailyBurn))} day(s).`
      );
      const periodEnd = new Date(balance.included?.period?.until ?? Date.now());
      const daysLeft = Math.max(0, Math.ceil((periodEnd.getTime() - Date.now()) / 86400000));
      if (daysLeft > 0 && dailyBurn * daysLeft > remaining) {
        lines.push(
          `Projection: the current rate runs the pool dry BEFORE the period ends (${daysLeft} day(s) left) -- compact early, delegate heavy reads to cheap children, keep contexts small.`
        );
      }
    } else {
      lines.push("Recent burn: none in the last 7 days.");
    }
    if (remaining <= 0) {
      lines.push("The pool is DRY: keep sessions minimal until the reset, or use a different provider.");
    }

    const lowMark = remaining <= 5 ? "LOW " : "";
    const footer = `${lowMark}credits $${remaining.toFixed(2)}/${allowance.toFixed(0)} | burn ~$${dailyBurn.toFixed(2)}/day`;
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
