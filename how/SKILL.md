---
name: how
description: "Use for \"how does X work\", code walkthroughs before changing something, and placement / ownership / layering questions (\"where should this live\", \"which package owns this\", \"is this the right layer\"). Explains subsystem architecture, runtime flow, onboarding mental models. Use why for motivation."
disable-model-invocation: true
---

# How

Explore the codebase to answer "how does X work?" questions.

If the scope is ambiguous, state your interpretation and explore. The user can redirect.

## 1. Explain

Delegate the exploration and explanation to one subagent that can inherit a `read-only` sandbox from the parent session. If read-only delegation is unavailable, investigate directly using only read and search operations.

### DeepSeek Harness

From a session set to **Read Only** (`/permission read-only` where supported), call the native in-process `subagent` with a short `description`. Put the user's question, relevant context, and the brief below in `prompt`.

### Codex

From a session with read-only permissions (`codex --sandbox read-only` in the CLI), call `spawn_agent` with `agent_type: "explorer"` when the tool exposes that field. Put the user's question, relevant context, and the brief below in `message`. Supply `task_name: "explain_code"` if required by the tool.

### Brief

> You are writing an architectural explanation for a senior engineer. Explore the codebase and write an explanation that a senior engineer unfamiliar with this area could read and walk away with a solid mental model. They should understand the architecture well enough to start working in it confidently. Use only read and search operations. Do not modify files or repository state.

## 2. Present

Wait for the subagent to finish, then present its output. Light edits for clarity or context from the conversation are fine. Do not substantially rewrite it. If you investigated directly, present your explanation.
