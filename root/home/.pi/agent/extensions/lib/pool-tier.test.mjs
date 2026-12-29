// Pool-tier tests: the reroute policy, exercised without pi.
// Run: node --test pool-tier.test.mjs (from this directory).

import test from "node:test";
import assert from "node:assert/strict";
import {
  resolveChildrenTier,
  modelNeedsReroute,
  rerouteSubagentInput,
  GO_TIER,
  LOCAL_CODER,
} from "./pool-tier.mjs";

test("healthy ollama pool: no tier, the default stands", () => {
  assert.equal(
    resolveChildrenTier({ ollamaDry: false, goKey: true, localModels: [] }),
    null
  );
});

test("dry ollama with a go key: children spill to the go tier", () => {
  assert.equal(
    resolveChildrenTier({ ollamaDry: true, goKey: true, localModels: [] }),
    GO_TIER
  );
});

test("both cloud pools out: the local coder takes over", () => {
  assert.equal(
    resolveChildrenTier({
      ollamaDry: true,
      goKey: false,
      localModels: ["llama3.1:8b", "qwen2.5-coder:7b"],
    }),
    LOCAL_CODER
  );
});

test("everything dry, no local models: no tier, nothing to reroute to", () => {
  assert.equal(
    resolveChildrenTier({ ollamaDry: true, goKey: false, localModels: null }),
    null
  );
});

test("no snapshot: no tier", () => {
  assert.equal(resolveChildrenTier(null), null);
});

test("unset model needs a reroute exactly when the pool is dry", () => {
  assert.equal(modelNeedsReroute(undefined, true), true);
  assert.equal(modelNeedsReroute(undefined, false), false);
  assert.equal(modelNeedsReroute("", true), true);
});

test("inherit never reroutes: it follows the live parent model", () => {
  assert.equal(modelNeedsReroute("inherit", true), false);
});

test("ollama-cloud models reroute only when dry; others never", () => {
  assert.equal(modelNeedsReroute("ollama-cloud/glm-5.3-flash", true), true);
  assert.equal(modelNeedsReroute("ollama-cloud/glm-5.3-flash", false), false);
  assert.equal(modelNeedsReroute("opencode-go/glm-5.3", true), false);
  assert.equal(modelNeedsReroute("venice/kimi-k2-7-code", true), false);
});

test("reroute rewrites a single launch that rode the default", () => {
  const input = { agent: "worker", task: "do the thing" };
  const count = rerouteSubagentInput(input, GO_TIER, true);
  assert.equal(count, 1);
  assert.equal(input.model, GO_TIER);
});

test("reroute leaves healthy and explicit models alone", () => {
  const input = { agent: "worker", task: "x", model: "opencode-go/glm-5.3" };
  assert.equal(rerouteSubagentInput(input, GO_TIER, true), 0);
  assert.equal(input.model, "opencode-go/glm-5.3");

  const inherited = { agent: "oracle", task: "x", model: "inherit" };
  assert.equal(rerouteSubagentInput(inherited, GO_TIER, true), 0);
  assert.equal(inherited.model, "inherit");
});

test("reroute handles a parallel batch, mixing defaults and pins", () => {
  const input = {
    tasks: [
      { agent: "scout", task: "a" }, // default -> reroute
      { agent: "worker", task: "b", model: "ollama-cloud/glm-5.3-flash" }, // dry pin -> reroute
      { agent: "reviewer", task: "c", model: "inherit" }, // alive -> keep
      { agent: "worker", task: "d", model: "opencode-go/glm-5.3" }, // alive -> keep
    ],
  };
  const count = rerouteSubagentInput(input, GO_TIER, true);
  assert.equal(count, 2);
  assert.equal(input.tasks[0].model, GO_TIER);
  assert.equal(input.tasks[1].model, GO_TIER);
  assert.equal(input.tasks[2].model, "inherit");
  assert.equal(input.tasks[3].model, "opencode-go/glm-5.3");
});

test("reroute covers the subagent_launch single form", () => {
  const input = { workflowRunId: "run-1", key: "step-2", agent: "worker", task: "x" };
  const count = rerouteSubagentInput(input, LOCAL_CODER, true);
  assert.equal(count, 1);
  assert.equal(input.model, LOCAL_CODER);
  assert.equal(input.task, "x"); // untouched
});

test("batch form: an absent top-level model is not a launch", () => {
  const input = { tasks: [{ agent: "scout", task: "y" }] };
  const count = rerouteSubagentInput(input, GO_TIER, true);
  assert.equal(count, 1); // the task, not the phantom top-level
  assert.equal("model" in input, false);
  assert.equal(input.tasks[0].model, GO_TIER);
});

test("no tier: the input passes through untouched", () => {
  const input = { agent: "worker", task: "x" };
  assert.equal(rerouteSubagentInput(input, null, true), 0);
  assert.equal("model" in input, false);
});

test("healthy pool: nothing reroutes even with a tier computed", () => {
  const input = { agent: "worker", task: "x" };
  // resolveChildrenTier returns null when healthy; simulate a caller
  // that still applies the dry check: the dry flag is what gates.
  assert.equal(rerouteSubagentInput(input, GO_TIER, false), 0);
  assert.equal("model" in input, false);
});
