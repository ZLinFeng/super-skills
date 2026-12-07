---
name: feature
description: Use when implementing a new feature or deliberately redesigning existing behavior. Choose the design, plan and delegate implementation, review the result, and verify it through the affected entry point.
---

### Feature

**You own the design. Plan, review, verify.** Delegate implementation. Stay in the lead.

For large, cross-cutting, or unattended work, use [figure-it-out](../figure-it-out/SKILL.md) when available.

1. Trace the affected subsystem.
2. [`architect`](../architect/SKILL.md) for the shape. If unavailable, sketch two designs for the types, signatures, and module boundaries. Choose the one with clearer state ownership and simpler call sites.
3. Write the throughput checkpoint as four todo items. A dimension that genuinely does not apply (single file, no fan-out) keeps its item with `n/a: <reason>` rather than being dropped:
   - **Blocking first steps.** Gates run before fan-out.
   - **Independent workstreams.** Disjoint files, services, or layers parallelize. Shared writes serialize.
   - **Shared mutable state.** Default to splitting the target (the **[separate-before-serializing-shared-state](references/separate-before-serializing-shared-state.md)** principle skill). Serialize only for real invariants.
   - **Smallest safe decomposition.** If one worker is best, name why.
4. Delegate code-writing to a subagent with a specific scope (file paths, named data shape and its organizing structure per **[principle-model-the-domain](references/model-the-domain.md)**, a state machine over scattered booleans, a table/registry over branching, a typed model over repeated shape assumptions, chosen before the delegate writes logic, and success criteria). Where supported, use your configured feature model and pick each subagent's reasoning level for the job. When the implementation admits multiple valid shapes (error handling, abstraction layer, test structure), delegate via the **arena** skill instead when available so the runners surface the alternatives and the cross-judge guards the pick. If **arena** is unavailable, compare alternatives against the same success criteria. Ask a separate reviewer to evaluate the choice when available. Mandatory: no skip-with-reason escape, and [Laziness Protocol](references/laziness-protocol.md) does not override it (the gain is review separation, not lines saved). A subagent forbidden to spawn owns the diff directly for its parent to review. When no subagent is available, own the diff directly and review it against the success criteria in a separate pass. No "standing by" reply that waits on a nested agent. Surgical edits, re-ground against the source for upstream-derived files. Port shared-primitive improvements to all consumers and verify each. Commit liberally when the task calls for commits.
5. Verify on the matching surface. Exercise the entry point that users call or interact with. "Inconclusive" or wrong-surface is not a pass. Flag it.
6. Keep the task's commits small and ordered. Rebase them when authorized. Stack follow-ups when requested.
   Use the **[sequence-verifiable-units](references/sequence-verifiable-units.md)** principle skill, building and verifying each small unit before the next. Commit each unit when the task calls for commits.
7. If the design is contested, `interrogate` before shipping when available. If that skill is unavailable, compare the disputed options against the success criteria and record the decision.
8. When authorized to open a pull request, run **Opening a PR** or follow the repository's pull request workflow if the playbook is unavailable.

Code-coupled work (one feature, one migration) goes to a single owner with the checkpoint inline. That owner fans out internally after the blocking phase. Parent-level fan-out is for slices that produce independent artifacts (audits, cross-subsystem investigations, competing experiments). Rewrite the checkpoint at phase boundaries. Spawn a fresh owner rather than chaining interrupts.

**Reply:** what you built, what you chose and why, the throughput checkpoint, open decisions. Tables for design alternatives.

Adapted from `skills/poteto-mode/playbooks/feature.md` in pstack 0.15.51 by Lauren Tan. The linked references reproduce the original bodies of `skills/principle-*/SKILL.md`. See the [MIT license](LICENSE).
