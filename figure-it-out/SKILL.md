---
name: figure-it-out
description: "Design an auditable playbook when no narrower one fits: a large migration, an ambitious multi-part change, or work a human reviews after stepping away. Scales rigor to the task, runs a hypothesis loop, and logs decisions."
---

# Figure it out

When the task as a whole matches no playbook, design one. Use this workflow for staged migrations that need a reviewable decision trail. The deliverable before any code is the workflow itself: a sequence of phases that scales rigor to the task, runs the scientific method, and leaves a decision trail a human can audit after stepping away.

## Start

Open a task list and add the phases below. Read each linked principle when its phase calls for it.

## Phase A: Frame

Ground first, then commit. Don't start the run until you can state:

- The definition of done as a falsifiable predicate (the **[prove-it-works](references/prove-it-works.md)** principle skill).
- Scope, quantified: rough units and effort, plus the blockers grounding surfaced.
- The rigor level, biased high. One-way doors and high blast radius get more. Reversible low-stakes steps get less. Rigor is gates and artifacts, not "try harder".

Present the framing and tradeoffs before committing to a long run. Reversible work proceeds (the **[never-block-on-the-human](references/never-block-on-the-human.md)** principle skill), but a multi-hour run earns one checkpoint.

## Phase B: Design the workflow

Decompose into atomic, independently-landable units. Sequence riskiest-unknown-first. Scaffold and verification come before features (the **[foundational-thinking](references/foundational-thinking.md)** principle skill).

- Build the verification harness before the work, with the baseline captured from the pre-change state, so the check reads as "old value vs new value".
- For one-way-door design decisions, run the **[architect](../architect/SKILL.md)** skill when available. Use **arena** when available if **architect** has not already run it. If neither skill can provide a comparison, compare two viable designs and record the tradeoffs. Skip the comparison for mechanical work whose shape is already concrete. A second arena over a settled design is over-engineering (the **[laziness-protocol](references/laziness-protocol.md)** principle skill).
- Decide what fans out. Parallelize only across seams, and give each worker its own worktree or branch when supported (the **[separate-before-serializing-shared-state](references/separate-before-serializing-shared-state.md)** principle skill). Don't over-fan. Use one owner when independent workspaces are unavailable. Pick each subagent's reasoning level for the job when supported.
- Write the designed phase list down. That list is what the human reviews.

Then execute the design. Add its steps to the task list as concrete items between the Phase C and Phase D entries. Run each under the Phase C loop discipline, and weave the Phase D log through them, a row as each step lands, rather than saving the whole trail for the end.

## Phase C: Run the loop

Each unit is an experiment. State the hypothesis, make the smallest change, measure against the predicate on the real artifact, keep it if it advanced, revert it if it didn't. Apply the **[sequence-verifiable-units](references/sequence-verifiable-units.md)** principle skill, verifying each unit before starting the next instead of batching checks at the end.

- Verify by inspecting the artifact, never a self-report. When something passes too easily, suspect the observation method before the system.
- Pair delegated work with a judge. If an independent judge is unavailable, inspect the artifact and rerun the check before accepting the work. If a worker games the gate, reset and harden the contract. If the gate itself is wrong, fix the gate in its own change rather than routing around it.
- A verdict is VERIFIED, NOT VERIFIED, or INCONCLUSIVE. Inconclusive is not a pass. Don't hide a negative.

## Phase D: Keep the audit trail

Log the run via the **show-me-your-work** skill when available. Otherwise, keep one log at `.audit/<task-slug>.tsv` and initialize it from the [decision log template](references/decision-log-template.tsv) if it does not exist. Append one row per decision. Record the timestamp, phase, and decision. Put the hypothesis or reason in `why`, the check and its evidence path in `evidence`, and the verdict in `result`. Check that the evidence resolves before handoff. Keep the trail local unless the requested delivery includes sharing it. The trail plus the diff is what lets the human come back and trust the work.

## Phase E: Verify and hand back

Check the whole against the Phase A predicate on the real product, not just the harness. Encode any recurring correction as a gate, a lint rule, a check, or a script (the **[encode-lessons-in-structure](references/encode-lessons-in-structure.md)** principle skill).

**Reply:** the playbook you designed, the rigor level and why, the decision-trail path, what's verified against the predicate, and what's still open.

Adapted from `skills/figure-it-out/SKILL.md` in pstack 0.15.51 by Lauren Tan. The linked principle references reproduce the original bodies of `skills/principle-*/SKILL.md`. The log template is from `skills/show-me-your-work/references/`. See the [MIT license](LICENSE).
