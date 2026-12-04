# ts-template

A Pi skill for creating a new full-stack TypeScript project from <https://github.com/ZLinFeng/ts-template>.

The template is fixed: a pnpm workspace with `apps/web` (React/Vite/shadcn/Tailwind), `apps/api` (Fastify/SQLite), `apps/admin` (Commander), `packages/shared` (TypeBox/HTTP client), plus `deploy/` and `e2e/`. The skill clones the template, runs the template's own `scripts/init-template.mjs` to replace the project name, npm scope and display name, removes the generator, installs dependencies, and runs `pnpm check` / `pnpm build`. It does not offer apps/packages subsets or Node.js/TypeScript version selection, and it does not migrate existing projects.

## Use

Put this directory under a discoverable location such as `.pi/skills/`, `.agents/skills/` or `~/.agents/skills/`, then run `/reload` in Pi. Start it with `/skill:ts-template` or `@ts-template`.

Requirements: Node.js **24.15+**, pnpm **11.20.0**, git, and network access to GitHub and the npm registry. If Node.js or pnpm is missing or mismatched, use the bundled installer for the current user:

```sh
# macOS / Linux
bash scripts/install-prerequisites.sh
export PATH="$HOME/.local/share/ts-template/bin:$PATH"

# Windows PowerShell
& '.\scripts\install-prerequisites.ps1'
$env:Path = "$env:LOCALAPPDATA\ts-template;$env:Path"
```

When needed, the installers provision Node.js 24.22.3 and pnpm 11.20.0 in a user-local directory. They do not install project dependencies.

## Flow

1. Inspect the target directory. If it is non-empty, the skill asks before overwriting or clearing anything; `.git` is preserved.
2. Ask for the missing identity values: `name` (kebab-case), `scope` (e.g. `@acme`) and `display-name` (e.g. `Acme App`).
3. Clone the template at `main` (to a temporary directory when the target is non-empty), verify the origin, record the commit and remove the template `.git`.
4. Run the template's rename script with `--dry-run` first, then for real, and delete `skills/` plus `scripts/init-template.mjs`.
5. Run `pnpm install --no-frozen-lockfile`, `pnpm install --frozen-lockfile`, `pnpm check` and `pnpm build`. E2E is optional.
6. Initialize a fresh `main` git repository only when the target did not already have `.git`; never commit, add a remote or push.

The template's rename script applies replacements in sequence, so `name` and `scope` must not contain the substring `best-ts`, and `display-name` must not contain `best-ts` or `Best TS Template`. Otherwise the inserted identity is replaced a second time and the script's self-check fails; the skill rejects these values up front. See `references/template.md` for the exact behavior and the `display-name` caveat.

## Manual equivalent

For an empty target, the core commands are:

```sh
git clone --depth 1 --single-branch --branch main \
  https://github.com/ZLinFeng/ts-template.git my-app
cd my-app
git remote get-url origin
rm -rf .git
node scripts/init-template.mjs \
  --name my-app --scope @my-acme --display-name "My App"
rm -rf skills scripts/init-template.mjs
pnpm install --no-frozen-lockfile
pnpm install --frozen-lockfile
pnpm check
pnpm build
```

The template's own README documents the app layout, API, tests, deployment and development commands. `references/template.md` records the upstream behavior this skill relies on, including the rename script's exact scope and the `display-name` caveat.

## Maintainer checks

There is no bundled generator test suite. To verify the skill, run its flow against a temporary target and confirm:

- the dry-run list contains only expected files;
- the root package name and all four `@scope/*` package names were replaced;
- `skills/` and `scripts/init-template.mjs` are gone, while `scripts/check-app.mjs` remains;
- `pnpm check` and `pnpm build` pass;
- no `best-ts` identifiers remain outside `node_modules`, `.git` and the regenerated lockfile.

Re-check the upstream repository when its `scripts/init-template.mjs`, `package.json` engine/package-manager pins or layout change.
