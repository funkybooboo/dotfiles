/**
 * Pool-tier -- the decision core of money-guard's subagent leg.
 *
 * Pure functions, no pi imports: money-guard.ts feeds them a pool
 * snapshot and a subagent tool-call input, they decide which model
 * children should launch on. Kept here so the policy is testable
 * without a pi session (node --test pool-tier.test.mjs).
 *
 * The policy, in one breath: the flash tier (ollama-cloud) is the
 * default children ride; when that pool is dry, children reroute to
 * opencode-go, and when no cloud pool is left, to the local ollama
 * coder model -- an agent that delegates must never die on a meter.
 */

// The local fallback: the best coder model this machine keeps pulled
// (models.json provider "ollama", localhost, free and unmetered).
export const LOCAL_CODER = "ollama/qwen2.5-coder:7b";

// The Go spill target, same model the session itself spills to.
export const GO_TIER = "opencode-go/glm-5.3";

/**
 * The tier children should launch on, or null when the configured
 * default is healthy and no reroute is needed.
 *
 * @param pools {{ollamaDry: boolean, goKey: boolean, localModels: string[] | null}}
 */
export function resolveChildrenTier(pools) {
  if (!pools) return null;
  if (!pools.ollamaDry) return null;
  if (pools.goKey) return GO_TIER;
  if ((pools.localModels ?? []).includes("qwen2.5-coder:7b")) return LOCAL_CODER;
  return null;
}

/**
 * Whether a requested model lands on a dry pool. An unset model
 * means the configured default (ollama-cloud flash), so it needs a
 * reroute exactly when that pool is dry. "inherit" follows the
 * parent session model, which is alive by definition.
 *
 * @param model {string | undefined | null}
 * @param ollamaDry {boolean}
 */
export function modelNeedsReroute(model, ollamaDry) {
  if (model === "inherit") return false;
  if (typeof model !== "string" || model === "") return ollamaDry;
  return ollamaDry && model.startsWith("ollama-cloud/");
}

/**
 * Reroutes a subagent/subagent-launch tool-call input in place.
 * The single form (agent + task) launches at the top level, so its
 * model field is the launch; the batch form (tasks[]) launches one
 * child per task, so the tasks' model fields are the launches and
 * an absent top-level model there is nothing (counting it would
 * double-book the default). Every launch that targets a dry pool
 * is rewritten to the tier. Returns how many launches were
 * rerouted. With no tier, the input passes through untouched.
 *
 * Only ollama-cloud targets are rewritten: the Go meter reports
 * "rate-limited" while still serving, so it is never treated as
 * dry here -- rerouting it would be a guess, not a measurement.
 *
 * @param input {{model?: string, tasks?: Array<{model?: string}>} & Record<string, unknown>}
 * @param tier {string | null}
 * @param ollamaDry {boolean}
 */
export function rerouteSubagentInput(input, tier, ollamaDry) {
  let count = 0;
  if (!input || !tier) return count;
  const batch = Array.isArray(input.tasks) && input.tasks.length > 0;
  if (batch) {
    for (const task of input.tasks) {
      if (task && modelNeedsReroute(task.model, ollamaDry)) {
        task.model = tier;
        count++;
      }
    }
  } else if (modelNeedsReroute(input.model, ollamaDry)) {
    input.model = tier;
    count++;
  }
  return count;
}
