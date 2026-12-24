/**
 * Compact Session Tool
 *
 * Lets the model trigger compaction at moments it chooses -- clean
 * subtask boundaries with meaningful work remaining -- instead of
 * waiting for the window-overflow threshold. The default instructions
 * shape a structured summary so nothing load-bearing evaporates.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { Type } from "typebox";

const STRUCTURED_INSTRUCTIONS = [
  "Summarize with a structured format:",
  "1. Goals: what the user asked for overall.",
  "2. Decisions: choices made and their reasons, verbatim where they carry nuance.",
  "3. State: files created or modified, commands run and their outcomes, pins and versions.",
  "4. Open threads: unfinished work, known risks, next steps the user named.",
  "5. Guard rails: constraints, rules, or thresholds the work must respect.",
  "Keep every path, number, and identifier exact; they are re-used, not re-derived.",
].join("\n");

export default function (pi: ExtensionAPI) {
  pi.registerTool({
    name: "compact_session",
    label: "Compact Session",
    description:
      "Compact the session now into a structured summary. Timing is the model's call: " +
      "clean subtask boundary, large context, real work remaining. Not for tidying up.",
    promptSnippet: "Compact the session at a smart moment with compact_session",
    promptGuidelines: [
      "Use compact_session when a subtask just closed, the context is large, and real work remains.",
      "Not at session end or between tiny tasks; the summarization pass costs more than it saves.",
    ],
    parameters: Type.Object({
      instructions: Type.Optional(
        Type.String({
          description:
            "Extra focus for the summary (e.g. 'keep the ansible variable changes'), merged into the structured default",
        })
      ),
    }),
    async execute(_toolCallId, params, _signal, _onUpdate, ctx) {
      const merged = params.instructions
        ? STRUCTURED_INSTRUCTIONS + "\nExtra focus: " + params.instructions
        : STRUCTURED_INSTRUCTIONS;
      ctx.compact({
        customInstructions: merged,
        onComplete: () => {
          if (ctx.hasUI) {
            ctx.ui.notify("Compaction completed", "info");
          }
        },
        onError: (error) => {
          if (ctx.hasUI) {
            ctx.ui.notify("Compaction failed: " + error.message, "error");
          }
        },
      });
      return {
        content: [
          {
            type: "text",
            text: "Compaction started with a structured summary; continue the task with the lighter context.",
          },
        ],
        details: { triggered: "model-chosen" },
      };
    },
  });
}
