/**
 * Compact Session Tool
 *
 * Lets the model trigger compaction at moments it chooses -- clean
 * subtask boundaries with meaningful work remaining -- instead of
 * waiting for the window-overflow threshold. The default instructions
 * shape a structured summary so nothing load-bearing evaporates.
 *
 * Compaction alone used to END the run: ctx.compact() tears the
 * tool's own run down to make room for the summarization, and no
 * queued message required another response afterwards, so the
 * session sat idle until the operator nudged it. The fix is the
 * other half of the contract (DEB-16): when compaction completes,
 * this extension queues a follow-up that continues the task on the
 * lighter context -- compact AND keep going. A cancelled compaction never queues
 * one (the operator said stop); a failed one queues it with the
 * full context still in place, because the work goes on regardless.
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

// The continuation queued after compaction. A user-role message the
// model cannot mistake for small talk: name the state, order the
// resume, forbid re-asking what the summary already holds.
const CONTINUE_MESSAGE =
  "Compaction finished; the structured summary now stands in for the " +
  "earlier context. Continue the task you were working on -- pick up " +
  "exactly where you left off, without re-asking the user anything the " +
  "summary records.";

export default function (pi: ExtensionAPI) {
  pi.registerTool({
    name: "compact_session",
    label: "Compact Session",
    description:
      "Compact the session now into a structured summary, then continue the task on " +
      "the lighter context. Timing is the model's call: clean subtask boundary, " +
      "large context, real work remaining. Not for tidying up.",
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

      // Compaction aborts this tool's own run (ctx.compact tears it
      // down to make room for the summarization), so the summary
      // lands while the session is IDLE -- and pi.sendUserMessage
      // with no options, sent while idle, fires immediately and
      // starts the fresh run. A followUp here would queue for the
      // end of a run that never comes: the exact halt this
      // extension closes. Only while still busy (another queued
      // continuation alive) does the followUp form apply.
      const sendContinuation = (text: string) => {
        if (ctx.isIdle()) {
          pi.sendUserMessage(text);
        } else {
          pi.sendUserMessage(text, { deliverAs: "followUp" });
        }
      };

      ctx.compact({
        customInstructions: merged,
        onComplete: () => {
          if (ctx.hasUI) {
            ctx.ui.notify("Compaction completed", "info");
          }
          sendContinuation(CONTINUE_MESSAGE);
        },
        onError: (error) => {
          if (ctx.hasUI) {
            ctx.ui.notify("Compaction failed: " + error.message, "error");
          }
          const cancelled = /cancel|abort/i.test(error.message ?? "");
          if (!cancelled) {
            sendContinuation(
              "Compaction failed, the full context is still in place. " +
                "Continue the task you were working on."
            );
          }
        },
      });
      return {
        content: [
          {
            type: "text",
            text: "Compaction started with a structured summary; a follow-up will continue the task on the lighter context.",
          },
        ],
        details: { triggered: "model-chosen" },
      };
    },
  });
}
