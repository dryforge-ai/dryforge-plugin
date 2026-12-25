<!-- split -->
This is the second part of `SKILL.md` and carries on where that file stops. Its paths are from the skill's folder.

<!-- /split -->
## PLAN — decomposition for parallel execution — `references/dependency-calc.md`

Force-load `references/output-format.md`, `references/dependency-calc.md`, `references/example-3doc.md`.
Write `.dryforge/plan.md` from the frozen spec. Per task: a **behavioral contract** (goal, work
targets [files | state | external], verification gate), thinking-base where not code-derivable,
shared-write guidance (prose). Compute the **Execution Graph** last — a **fenced `yaml` block** with
`depends` (the only encoded judgment), `regen_barriers`, and the optional per-task `risk` using
**exactly the enum `RISKY | MECHANICAL | NONE`** (never an ad-hoc value like "high"/"low"). go follows
it and never re-judges. **Scaffold is
not a task.** (Any task-order/dependency graph the input carried was discarded in DECOMPOSE; PLAN
always computes the graph fresh from the spec.) **Trace gate:** every
spec requirement maps to ≥1 task (forward); every task grounds in a spec requirement (no orphan); the
Execution Graph parses.

## HANDOFF — governing doc + assemble — `references/output-format.md`

Force-load `references/output-format.md` (+ first cycle: `references/foundation-format.md`).

1. **Write `.dryforge/handoff.md`** — the governing doc. The item list is `output-format.md`'s
   contract — it owns the list (document roles + conflict resolution, file locations, execution
   shape, hard gates, uncaptured intent). (Because produce
   captures intent directly, this handoff is richer.)
2. **First cycle — the Foundation is already written (at SPEC); here, fill the governing parts around
   it.** HANDOFF does **not** originate the Foundation — it *assembles*. Keep the Foundation clearly
   labeled "Non-executable project context," separated from the governing parts, so `go` never mistakes
   a hard gate for project context. Delta: there is no Foundation.
3. **Write the 3-doc to `.dryforge/` — do not touch git.** Do not touch `.gitignore` and commit
   nothing (`go` owns git; produce=documents / run=git). If an input file is an untracked file *inside*
   the repo, advise the user to move it out or add it to `.gitignore` (produce does not delete the
   user's input itself).

**Completion bar:** handoff written (+ first cycle: Foundation assembled), the three files in
`.dryforge/`, git untouched.

## 3-doc-gate — the final backstop — `references/3-doc-gate.md`

Force-load `references/3-doc-gate.md` (+ first cycle: `references/first-cycle-review.md`). Dispatch a
fresh subagent that has **not** seen the dialogue; give it the 3-doc only (it may read the code),
read-only, returning a **structured list** (no raw dump). **A single holistic review** — executability
(aim explicitly at the output/interface contract), plus, **first cycle only, a foundation-sufficiency
*lens*** within the same review (`first-cycle-review.md` rubric on the written Foundation — not a
second dispatch). It is the *final* backstop and should find little, because intent-completeness
already routed the guesses to the user. Empty → the user gate. A blocker → the orchestrator relays it to the user,
fixes only the stage it belongs to, then re-runs the gate; a surviving blocker → escalate. (The machine
0-signal gates — coverage gap, orphan, graph parse — are cheap; keep them in place.)

## USER GATE — the one human checkpoint

Present the completed, verified 3-doc to the user: *"Review this and confirm. If it's right, proceed;
if not, tell me and I'll fix."* On approval, tell the user to **invoke the `go` skill in this
session** to execute. Autonomy is executing an **approved** spec, not setting intent — one gate, at
the end (outside ELICIT's dialogue and the intent-completeness loopback, the only mid-run exception
is the REVIEW(A) reopen). Produce → run is one session — the design
context carries into go — but **the 3-doc, not the dialogue, is the authority** (it is archived and
read by later cycles, so it must be self-sufficient).

## Completion gate (avoid self-judgment A=A)

The **target you work toward** is the ELICIT exit bar (no guess survives on a load-bearing decision) (above) + the deterministic 0-signals —
*that* is what "done" means. The 3-doc-gate is a separate **independent audit you should expect to
pass with nothing found**; it is not the bar you aim at, and you never do shallow work expecting it to
catch the rest (reward-hacking — Core principles).

Done only when ALL hold:
- **ELICIT completeness bar met:** every load-bearing dimension the domain implies was surfaced to the
  user and settled (or explicitly marked N/A with a reason) — recorded in the spec, not left for the
  gate to discover.
- **Deterministic 0-signals:** coverage gaps = 0, orphan tasks = 0, Execution Graph parses.
- **3-doc-gate clear (insurance):** the independent fresh subagent returned no blocking item. A finding
  here is an **ELICIT failure that escaped**, not a normal step — fix the stage it belongs to and treat
  it as a signal you closed the dialogue too early; residual → escalate to the user, never self-fill.
