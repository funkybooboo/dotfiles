/**
 * Model Switch Extension
 *
 * Lets the model tune ITSELF when good reason shows: switch the
 * session's model tier (switch_model) for real stretches, or just the
 * thinking level (set_thinking) for short ones -- thinking is
 * output-side, so a level change costs no cache re-send. Flagship
 * stays the session default; every change must argue for itself.
 *
 * Guard rails:
 * - A cost-motivated tier switch must break even: the one-time uncached
 *   re-send has to be repaid by cached-rate savings within the turns
 *   the model expects. The break-even count is computed and returned.
 * - A dwell floor (MIN_DWELL_TURNS) refuses yo-yo switching; the
 *   operator's explicit ask bypasses it.
 * - Tiers are declared here, not model ids in the agent's vocabulary:
 *   the catalog can change without retraining behavior.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { StringEnum } from "@earendil-works/pi-ai";
import { Type } from "typebox";

interface Tier {
  model: string; // "provider/model-id"
  thinking: string;
  inputUsdPerM: number; // fresh input rate, for break-even math
  cachedUsdPerM: number; // cached input rate, for break-even math
}

const TIERS: Record<string, Tier> = {
  judgment: { model: "ollama-cloud/glm-5.3", thinking: "high", inputUsdPerM: 1.4, cachedUsdPerM: 0.26 },
  workhorse: { model: "ollama-cloud/glm-5.3-flash", thinking: "medium", inputUsdPerM: 0.15, cachedUsdPerM: 0.03 },
  reader: { model: "ollama-cloud/deepseek-v4.1-flash", thinking: "medium", inputUsdPerM: 0.3, cachedUsdPerM: 0.006 },
  "code-specialist": { model: "ollama-cloud/kimi-k2.7-code", thinking: "high", inputUsdPerM: 0.95, cachedUsdPerM: 0.19 },
  nano: { model: "ollama-cloud/gpt-oss:20b", thinking: "medium", inputUsdPerM: 0.07, cachedUsdPerM: 0.035 },
};

const MIN_DWELL_TURNS = 8;
const OPERATOR_BYPASS = /operator|user asked|nate/i;

function breakEvenTurns(from: Tier, to: Tier): number | null {
  const cachedDelta = from.cachedUsdPerM - to.cachedUsdPerM;
  if (cachedDelta <= 0) return null; // upward or sideways: quality reasons, not cost math
  return Math.ceil(to.inputUsdPerM / cachedDelta);
}

export default function (pi: ExtensionAPI) {
  let turnCount = 0;
  let lastSwitchTurn = -MIN_DWELL_TURNS; // first switch is always allowed
  let currentTier: Tier | null = null;

  pi.on("turn_start", async () => {
    turnCount++;
  });

  pi.registerTool({
    name: "switch_model",
    label: "Switch Model",
    description:
      "Switch THIS session's model tier when good reason shows: a long mechanical grind ahead " +
      "(workhorse), a long read-heavy stretch (reader), hard focused code (code-specialist). " +
      "Flagship judgment is the default; switch back to judgment when decisions return. " +
      "Every switch re-sends the whole context once uncached -- only worth it for real stretches.",
    promptSnippet: "Switch the session's model tier when a stretch justifies it",
    promptGuidelines: [
      "Use switch_model for real stretches, not single turns: drop to workhorse when a long grind of small mechanical steps lies ahead and flagship judgment would sit idle; drop to reader when the next stretch is mostly reading large material into context.",
      "Prefer a subagent over switch_model when the work is a bounded task a child can complete and report; switch_model is for when the work IS the conversation.",
      "Return to judgment with switch_model when decisions, design, or delicate prose return to the conversation.",
    ],
    parameters: Type.Object({
      to: StringEnum(["judgment", "workhorse", "reader", "code-specialist", "nano"] as const),
      because: Type.String({
        description:
          "The reason, one sentence, strong enough to justify the switch -- it is shown to the operator",
      }),
    }),
    async execute(_toolCallId, params, _signal, _onUpdate, ctx) {
      const target = TIERS[params.to];
      if (!target) {
        return { content: [{ type: "text", text: `Unknown tier: ${params.to}` }], details: {} };
      }

      // Dwell floor, bypassed by the operator's explicit ask
      const since = turnCount - lastSwitchTurn;
      if (since < MIN_DWELL_TURNS && !OPERATOR_BYPASS.test(params.because)) {
        return {
          content: [
            {
              type: "text",
              text:
                `Refused: switched only ${since} turn(s) ago (dwell floor ${MIN_DWELL_TURNS}). ` +
                "Let the stretch prove itself, or state that the operator asked for the switch.",
            },
          ],
          details: { refused: "dwell" },
        };
      }

      const [provider, ...rest] = target.model.split("/");
      const model = ctx.modelRegistry?.find(provider, rest.join("/"));
      if (!model) {
        return {
          content: [
            {
              type: "text",
              text: `Tier ${params.to} resolves to ${target.model}, which is not in the model registry. Not switched.`,
            },
          ],
          details: { refused: "registry" },
        };
      }

      const success = await pi.setModel(model);
      if (!success) {
        return {
          content: [{ type: "text", text: `Switch to ${target.model} failed (auth or provider not ready).` }],
          details: { refused: "setModel" },
        };
      }
      pi.setThinkingLevel(target.thinking);

      currentTier = target;
      lastSwitchTurn = turnCount;

      // Break-even honesty for cost-motivated (downward) switches
      const usage = ctx.getContextUsage?.();
      const contextTokens = usage?.tokens ?? 0;
      const oneTimeUsd = (contextTokens / 1_000_000) * target.inputUsdPerM;
      const from = currentTier; // target after assignment; math vs judgment baseline
      const baseline = TIERS.judgment;
      const be = breakEvenTurns(baseline, from);
      const economics =
        be === null
          ? "Quality-motivated switch; cost math does not apply."
          : `One-time re-send ~$${oneTimeUsd.toFixed(2)}; break-even ~${be} turn(s) of cached-rate savings -- switch only with at least that much work ahead.`;

      if (ctx.hasUI) {
        ctx.ui.notify(`Model: ${params.to} (${target.model}) -- ${params.because.slice(0, 80)}`, "info");
      }

      return {
        content: [
          {
            type: "text",
            text:
              `Switched to ${params.to} (${target.model}, thinking ${target.thinking}). ` +
              economics +
              " Return to judgment when decisions return.",
          },
        ],
        details: { tier: params.to, model: target.model, because: params.because },
      };
    },
  });

  pi.registerTool({
    name: "set_thinking",
    label: "Set Thinking",
    description:
      "Set THIS session's thinking level. The free knob: thinking is output-side, so a level " +
      "change never re-sends context and never breaks the prefix cache. Drop it for short " +
      "mechanical stretches (where a model switch cannot break even), raise it for tricky ones.",
    promptSnippet: "Adjust the session's thinking level with set_thinking",
    promptGuidelines: [
      "Use set_thinking for stretches too short to pay a model switch: drop to medium or low for a few mechanical turns on the judgment model, then restore high when reasoning matters again.",
      "Do not use set_thinking at session end or for single trivial turns; the level is clamped to what the current model supports.",
    ],
    parameters: Type.Object({
      level: StringEnum(["off", "minimal", "low", "medium", "high", "xhigh", "max"] as const),
      because: Type.String({
        description: "The reason, one sentence -- it is shown to the operator",
      }),
    }),
    async execute(_toolCallId, params, _signal, _onUpdate, ctx) {
      pi.setThinkingLevel(params.level);

      if (ctx.hasUI) {
        ctx.ui.notify(`Thinking: ${params.level} -- ${params.because.slice(0, 80)}`, "info");
      }

      return {
        content: [
          {
            type: "text",
            text:
              `Thinking level set to ${params.level}. Output-side only: no cache cost, no context re-send. ` +
              "Restore high when reasoning work returns.",
          },
        ],
        details: { level: params.level, because: params.because },
      };
    },
  });
}
