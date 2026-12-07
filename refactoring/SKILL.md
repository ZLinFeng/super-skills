---
name: refactoring
description: Use for focused to medium code refactoring that reshapes the structure and preserves observable behavior. Pin the current contract and verify each step against it.
---

### Refactoring

**You own the contract. The structure changes. The behavior does not.** Distinct from Feature, which adds behavior, and Bug fix, which corrects it.

If the cleanup reveals a missing feature or a real bug, split it out and ship the structural change first against the pinned contract. A redesign is allowed, but name it and route to [Feature](../feature/SKILL.md) when available. Large or cross-cutting structural work belongs to the **[figure-it-out](../figure-it-out/SKILL.md)** skill when available. This skill is the focused-to-medium change.

1. Pin the behavior contract first. Trace the affected subsystem to learn the contract, then write a characterization test, snapshot, or equivalence harness that captures current behavior before any structure moves. If the area has no coverage, write the pin before touching structure. Type check and lint are not a pin.
2. Name the structure the code is missing per **[principle-model-the-domain](references/model-the-domain.md)**. Boring code stays when the shape is already clear and local. The reshape must delete branches or invalid states, not add indirection.
3. Name the target shape. State what the module layout, types, and call graph should be if built today (**[principle-foundational-thinking](references/foundational-thinking.md)**, **[principle-redesign-from-first-principles](references/redesign-from-first-principles.md)**). When designing types or function signatures, read and apply **[principle-type-system-discipline](references/type-system-discipline.md)**. If the target crosses a function boundary, run the **[architect](../architect/SKILL.md)** skill for the shape before the move when the session can invoke it.
4. Subtract before you add. Delete dead code, collapse one-caller wrappers, drop redundant validators, and remove orphan references before introducing the new shape (**[principle-subtract-before-you-add](references/subtract-before-you-add.md)**). The smallest change that reaches the target shape ships (**[principle-laziness-protocol](references/laziness-protocol.md)**). A speculative cleanup that "might help" gets reverted.
5. Move in small behavior-preserving steps, each keeping the pin green. For internal API reshapes covered by the linked principle, migrate every caller and delete the old API in the same wave (**[principle-migrate-callers-then-delete-legacy-apis](references/migrate-callers-then-delete-legacy-apis.md)**). In that migration, no compatibility shims, no parallel old-and-new paths. Spot-check every rename against the actual files. Renames silently miss usages in strings, prose, and back-references. When a subagent is available, delegate the mechanical edits to it with a specific scope (file paths, the names being moved, the behavior to hold). Where supported, use your configured refactoring model and pick each subagent's reasoning level for the job.
6. Prove behavior is unchanged on the real artifact, not "it compiles" (**[principle-prove-it-works](references/prove-it-works.md)**). For larger reshapes, run an equivalence check: a script that diffs old-vs-new outputs, a recorded baseline replayed against the new code, or a smoke run on the matching surface via the relevant control skill when available.
7. Confirm the change is worth keeping. The success measure is reduced reader load (**[principle-minimize-reader-load](references/minimize-reader-load.md)**). If the diff does not lower reader load somewhere, revert it.
8. When the task calls for commits, use small ordered commits. Rebase the task's commits when authorized. A subtraction commit, then the reshape, then any follow-on cleanup. Shape them with the **[sequence-verifiable-units](references/sequence-verifiable-units.md)** principle skill, so each behavior-preserving slice stays green before the next. When authorized to open a pull request, run **Opening a PR** or follow the repository's pull request workflow if the playbook is unavailable.

**Reply:** the structure that changed, the pin you held it against, the equivalence proof, the reader-load delta, what shipped and what got reverted. No new behavior.

Adapted from `skills/poteto-mode/playbooks/refactoring.md` in pstack 0.15.51 by Lauren Tan. The linked references reproduce the original bodies of `skills/principle-*/SKILL.md`. See the [MIT license](LICENSE).
