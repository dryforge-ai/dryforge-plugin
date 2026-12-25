<!-- split -->
This is the second part of `SKILL.md` and carries on where that file stops. Its paths are from the skill's folder.

<!-- /split -->
11. **Fix if needed** — lightweight fix path for trivial advisories (MUST triage); fix-dispatch
    substantive findings. Fixes may touch **code or harness**. Re-run per `harness-lifecycle.md`:
    code changed → re-run completion gate; harness changed → re-run harness review; both → both. A
    finding about a doc/code mismatch **outside this cycle's change scope** is not fixed here — record
    it in `docs/tracking/findings.md` and defer (scope-limited delta).

12. **User gate.** Present for approval. **First cycle:** present the code result **and** the harness
    as a reconciliation against the decisions the user took part in — *"the [X] we agreed is
    recorded in the harness as [this]"* — **not** a raw document dump. **Later cycle:** include a
    harness-change summary in the result report.

13. **Archive (move) + mark.** On approval, **move** the active 3-doc into `.dryforge/NNN/` — copy
    `.dryforge/{handoff,spec,plan}.md` into the new highest+1 dir, **then delete them from the
    `.dryforge/` root** (archiving is a move, not a copy — leave no stale active 3-doc at root). Write
    `.dryforge/status.json` (`{ "initialized": true }`) if absent — the local marker that makes the
    next cycle a delta.

**Advancing waves.** Sequential waves advance immediately after commit verification — no gate to
wait for. For parallel waves, the next wave's provisioning SHOULD overlap the current wave's
integration gate (`orchestration.md`, Advancing waves), but dispatch waits for a green gate.
Fall back to fully serial advance if uncertain.

Mechanics, subagent dispatch constraints, status protocol, context budget, and failure handling live in
`references/orchestration.md`.

## Completion gate (avoid self-judgment A=A)

Done only when ALL hold — on **evidence**, not assertion:
- every wave merged; every spec requirement traced to a merged task; zero open
  `BLOCKED` / needs-fix. **"Zero open BLOCKED" is not "counted as done"** — each BLOCKED task must have
  **completed escalation to the user** (the user has been told and has resolved its disposition) with
  its **worktree preserved** for diagnosis; a BLOCKED task may never be silently tallied into "done".
- every `DONE_WITH_CONCERNS` concern **resolved (fix-dispatched) or explicitly accepted and
  recorded** (at code-review or by the user) — a flagged concern is never silently carried into
  "done".
- a **final full check** — **all** of the project's verify commands (whatever the stack actually has
  — e.g. typecheck / lint / test / build, or fewer; including any genuinely expensive end-only step
  deferred from the per-wave gate) on the integrated base **exit 0, with the commands and
  exit codes captured and shown** (not "looks green"). **Why re-run everything when each wave already
  passed:** a per-wave gate proves each wave green *in isolation*, but the integrated result can break
  on **cross-wave interactions** that no single wave's gate could see — so the completion gate re-runs
  the full verify set against the whole base as the final, all-together check. Running the
  full verify set every wave is the **safe baseline**; narrowing to an **affected-only** subset is an
  optional efficiency lever for **intermediate (per-wave) gates only** — never for the completion
  gate. Affected-only is permitted when the project's test runner supports change-based filtering
  (e.g. the test runner's change-based filter — `--changed`, `--since`, `--lf`, or equivalent). When
  using
  affected-only, record what was skipped so the completion gate's full run covers it. The
  **completion gate always runs the full verify set** — it is the cross-wave safety net.
- **runtime smoke** — **in addition to** the verify commands above (which prove the code compiles
  and tests pass): when the spec declares a running server or service, start it, send one
  health-check or minimal request, confirm a 2xx response, then stop. A green build proves the
  code compiles; a runtime smoke proves it boots and responds. Skip only when the project has no
  runnable server component.
- **An unevaluable check is a fail, not a pass.** A verify or smoke command counts as green only when
  its **assertion itself evaluated and reported success** — exit 0 *from the assertion*, or the
  expected output actually observed. If the assertion could not run (the command errored before
  asserting, the server never came up, the matched output was empty, the response couldn't be parsed),
  that is a **failure** — diagnose it, fix the check (or the code), and re-run until the assertion
  genuinely passes. **Never infer a pass from side-effects** ("the server logged the request", "a file
  appeared", "no error printed") when the declared assertion did not itself succeed; a check you can't
  evaluate is not evidence. (This is A=A self-judgment applied to the gate's own evidence — see header.)
- no residual escalation outstanding — every task that returned `NEEDS_CONTEXT` / `BLOCKED` was
  resolved through the bounded escalation ladder, and any escalation that **reached the user** was
  **synchronous** (the orchestrator pauses the run and waits for the user's
  response — never a silent hang or a timeout-drop). Subagents themselves never ask the user directly
  (the prompt files carry that fresh-session rule); only the orchestrator relays escalations to the user.

## Finish

After the harness step, final review, user approval, and 3-doc archiving (steps 9–13 above):

- **Greenfield (base = main) →** work is already on main. Notify the user that the project is
  complete on main. No merge needed.
- **Existing project (base = feature branch) →** ask the user **how to integrate**:
  - **Merge to main →** fetch and confirm main has not moved (if it has, re-integrate / escalate);
    merge the feature branch with **`--no-ff`** **from a checkout on the main branch**. **On
    conflict, abort and escalate.** After confirming the merge, clean up branches.
  - **Open a PR / push →** push the feature branch; leave integration to the project's review flow.
  - **Hand off only →** keep the feature branch intact.
  Never integrate on your own.
