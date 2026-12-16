/**
 * Markdown Guard Extension
 *
 * Blocks agents from creating new markdown files nobody asked for:
 * self-justification notes, session summaries, plans written to /tmp or
 * the repo that no human asked to exist. Nothing enforces them, nobody
 * reads them, and they rot. Code comments are governed by the craft
 * skill's rules instead; this guard only covers files.
 *
 * A new .md file passes only when the operator solicited it: the file's
 * basename appears in a user message in this session.
 *
 * Covers:
 *   - write: a path ending in .md that does not already exist
 *   - bash:  redirection/tee targets ending in .md that do not exist
 *
 * Editing an existing .md file is always allowed, so docs, ADRs, and
 * README workflows are unaffected.
 */

import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
import { isToolCallEventType } from "@earendil-works/pi-coding-agent";
import * as fs from "node:fs";
import * as path from "node:path";

// Redirection and tee targets in bash commands: `> notes.md`, `>> x.md`,
// `tee notes.md`, `tee -a notes.md`.
const REDIRECT_MD_RE = /(?:>>|>|tee\s+(?:-a\s+)?)["']?([^\s;&|"'`]+\.md)\b/gi;

function isMarkdown(target: string): boolean {
  return target.toLowerCase().endsWith(".md");
}

// Skill authoring is explicit operator work by definition: SKILL.md and
// reference files under any skills/ directory pass without a filename
// mention (the operator names the skill, not the file).
function isHarnessAuthoring(target: string): boolean {
  return /(^|\/)skills\//.test(target);
}

// Operator-solicited when the basename (with or without extension)
// appears in any user message text in the session.
function isSolicited(target: string, userTexts: string[]): boolean {
  const base = path.basename(target);
  const stem = base.replace(/\.md$/i, "");
  for (const text of userTexts) {
    if (text.includes(base) || (stem.length > 2 && text.includes(stem))) return true;
  }
  return false;
}

// Extract text from user message entries, tolerating string or block-array
// content shapes.
function collectUserTexts(entries: unknown[]): string[] {
  const texts: string[] = [];
  for (const entry of entries) {
    const e = entry as Record<string, unknown>;
    if (e.type !== "message") continue;
    const message = e.message as Record<string, unknown> | undefined;
    if (!message || message.role !== "user") continue;
    const content = message.content;
    if (typeof content === "string") {
      texts.push(content);
    } else if (Array.isArray(content)) {
      for (const block of content) {
        const b = block as Record<string, unknown>;
        if (typeof b.text === "string") texts.push(b.text);
      }
    }
  }
  return texts;
}

function blockReason(target: string): string {
  return (
    `Blocked creating new markdown file "${target}": unsolicited. ` +
    "Agents do not create .md files to narrate, justify, or summarize their own work -- " +
    "nobody reads them and nothing enforces them. Put the content in your reply, or in " +
    "an existing tracked file. If the user asked for this new file, say so in your reply " +
    "and include the content there; once the user names the file, the guard will pass it."
  );
}

export default function (pi: ExtensionAPI) {
  pi.on("tool_call", async (event, ctx) => {
    let targets: string[] = [];

    if (isToolCallEventType("write", event)) {
      const target = event.input.path as string;
      if (isMarkdown(target) && !isHarnessAuthoring(target) && !fs.existsSync(target)) {
        targets = [target];
      }
    } else if (isToolCallEventType("bash", event)) {
      const command = event.input.command as string;
      const matches = [...command.matchAll(REDIRECT_MD_RE)];
      targets = matches
        .map((m) => m[1])
        .filter((t) => !isHarnessAuthoring(t) && !fs.existsSync(t));
    }

    if (targets.length === 0) return;

    let userTexts: string[] = [];
    try {
      userTexts = collectUserTexts(ctx.sessionManager.getEntries() as unknown[]);
    } catch {
      userTexts = [];
    }

    const blocked = targets.filter((t) => !isSolicited(t, userTexts));
    if (blocked.length === 0) return;

    if (ctx.hasUI) {
      ctx.ui.notify(
        `Blocked creating new markdown file(s): ${blocked.join(", ")} (unsolicited)`,
        "warning",
      );
    }
    return { block: true, reason: blockReason(blocked[0]) };
  });
}
