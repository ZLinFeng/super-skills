# ts-template 调研记录

本 skill 依赖的上游模板是 <https://github.com/ZLinFeng/ts-template>，默认分支 `main`。调研时的提交为 `812194e1a3f2debde02919432bc066bb17b5e744`（`fix: regenerate lockfile before frozen install after rename`）。上游后续可能变化；如果克隆后的脚本行为与本文件不符，先停止并重新核对上游，不要用旧假设强行生成。

## 模板身份和替换规则

模板仓库自身使用一套可运行的默认身份：

| 项目      | 模板值             | 改名后           |
| --------- | ------------------ | ---------------- |
| 根包名    | `best-ts-template` | `--name`         |
| npm scope | `@best-ts`         | `--scope`        |
| 显示名    | `Best TS Template` | `--display-name` |
| Admin CLI | `best-ts-admin`    | `<name>-admin`   |

`scripts/init-template.mjs` 是模板提供的**一次性**改名脚本，必须从模板根目录运行。它大致执行：

1. 校验 `--name`（小写 kebab-case，正则 `^[a-z][a-z0-9]*(?:-[a-z0-9]+)*$`）、`--scope`（`@` 开头的小写 scope，正则 `^@[a-z0-9][a-z0-9._-]*$`）和 `--display-name`（非空、≤80 字符、无控制字符/换行/`<`/`>`）。
2. 在模板根目录递归收集文本文件，跳过 `.git`、`.data`、`.turbo`、`.next`、`blob-report`、`coverage`、`dist`、`node_modules`、`playwright-report`、`skills`、`test-results`，以及 `pnpm-lock.yaml` 和脚本自身；大于 2 MiB 或含 NUL 的文件也跳过。
3. 按“先长后短”的顺序替换：`best-ts-template` → `name`，`@best-ts` → `scope`，`best-ts` → `name`，`Best TS Template` → `display-name`。
4. 删除 README 和 CI 配置中 `<!-- template:start -->` / `<!-- template:end -->`（或 `# template:start/end`）之间的模板说明块。
5. 自检：根 `package.json` 名称等于 `name`；`apps/api`、`apps/web`、`apps/admin`、`packages/shared` 的包名都以 `scope/` 开头；`apps/admin/package.json` 有 `<name>-admin` bin 且 `build:bin` 输出 `dist/<name>-admin`；再扫描是否残留 `best-ts` 或 `Best TS Template`。
6. 默认要求当前根包名仍是 `best-ts-template`；`--force` 只用于有意清理已改名目录中的残留标识，不是正常流程的一部分。

### 已知替换边界

替换是按顺序对已经是新内容的文本再次执行的，所以项目身份里如果含有模板标识，会被二次替换。调研时实测：`--name best-ts-app` 会把根包名写成 `best-ts-app-app`，随后自检失败；`--scope @best-ts-team` 也会被后续的 `best-ts` 替换破坏。`display-name` 若包含 `best-ts` 或 `Best TS Template`，残留自检同样会失败。因此本 skill 在接受输入前就禁止 `name`、`scope` 含 `best-ts`，禁止 `display-name` 含 `best-ts` 或 `Best TS Template`；如果用户坚持使用这类名称，需要先改造上游脚本，不能靠本 skill 绕过。

改名脚本不会修改 `pnpm-lock.yaml`（它被显式跳过），所以改名后必须重新安装依赖。脚本也不会修改 `skills/` 下的生成器文件；生成新项目后应删除 `skills/` 和 `scripts/init-template.mjs`，但保留 `scripts/check-app.mjs`。

`--display-name` 在当前模板中只替换 README 标题和残留标识检查中的显示名。Web 的 `apps/web/index.html` `<title>` 和页面 `<h1>` 是「任务清单」，不参与替换；这是模板现状，不是本 skill 的遗漏。若用户要求改 Web 品牌标题，需要作为额外修改单独确认，并同步更新相关测试。

## 固定技术栈

| 目录              | 内容                                                                   |
| ----------------- | ---------------------------------------------------------------------- |
| `apps/web`        | Vite 8、React 19、shadcn/ui、Tailwind CSS、Vitest + jsdom + MSW        |
| `apps/api`        | Fastify 5、TypeBox、YAML 配置、SQLite（开发默认 `.data/tasks.sqlite`） |
| `apps/admin`      | Commander CLI，通过 HTTP 访问 API；可构建 Bun 单文件二进制             |
| `packages/shared` | TypeBox schema、共享类型、Web/CLI 共用的 HTTP 客户端                   |
| `deploy/`         | API/Web Dockerfile、Docker Compose、Kubernetes/Kustomize               |
| `e2e/`            | Playwright，自包含本地模式或远程环境模式                               |

根 `package.json` 的关键约束（调研时）：

- `engines.node`: `>=24.15.0`
- `packageManager`: `pnpm@11.20.0`
- `.nvmrc`: `24`
- TypeScript: `~6.0.3`
- 主要脚本：`pnpm check`（format/lint/typecheck/test）、`pnpm build`、`pnpm dev`、`pnpm test:e2e`、`pnpm build:admin:bin`

模板要求 Node.js 24.15+ 和 pnpm 11.20.0；本 skill 的前置安装脚本会把 Node.js 24.22.3 和 pnpm 11.20.0 安装到用户目录，避免用旧 Node 或 pnpm 生成项目。

## 改名后的必要步骤

1. `pnpm install --no-frozen-lockfile`：重新生成 lockfile，修掉仍指向 `@best-ts/*` 的 workspace specifier。
2. `pnpm install --frozen-lockfile`：验证 lockfile 可复现；模板 CI 和 Docker 构建默认使用 frozen 模式。
3. `pnpm check`：Prettier、Oxlint、TypeScript、Vitest。
4. `pnpm build`：构建 shared、api、web、admin。各应用的 `build` 会先运行 `check:fix`，可能改写文件。
5. 可选 `pnpm test:e2e`：需要先安装 Chromium；网络受限时可复用本机 Chrome（`E2E_BROWSER_CHANNEL=chrome`）。

不要手工编辑 lockfile 或批量替换源码中的旧标识。改名脚本已经做了自检；如果自检失败，优先检查上游模板是否变化，而不是在生成项目里打补丁。

## 验证记录

在 Node.js v24.19.0 + pnpm 11.20.0 上，以调研提交执行本流程：`--name acme-app --scope @acme --display-name "Acme App"` 修改 27 个文件；删除生成器并重新安装后，`pnpm check`（8 个测试文件、49 个测试）和 `pnpm build` 均通过；lockfile 中的 `@best-ts/*` 已被替换为 `@acme/*`。另外用 `--name best-ts-app` 复现了上文的二次替换失败。

## 安全边界

- 只从 `https://github.com/ZLinFeng/ts-template.git` 克隆；克隆后先核对 `remote get-url origin`，再删除模板 `.git` 或运行脚本。
- 目标非空时先克隆到临时目录，改名和验证后再按用户选择覆盖/清空复制；保留目标原有 `.git` 和无关文件。
- 覆盖前列出冲突路径，遇到符号链接或文件/目录同名冲突时暂停；不要在文件系统根目录或用户主目录清空/覆盖。
- 不自动 `git commit`、`git push`、创建远程仓库，也不自动启动开发服务器。
- 模板脚本失败、依赖安装失败或检查失败时保留现场，报告路径和失败步骤；不要删除目录后静默重试。

## 验收清单

- 目标根 `package.json` 的 `name` 等于 `--name`，`packageManager` 仍是 `pnpm@11.20.0`。
- `apps/api`、`apps/web`、`apps/admin`、`packages/shared` 的包名都以 `--scope/` 开头。
- `apps/admin/package.json` 的 bin 为 `<name>-admin`，`build:bin` 指向 `dist/<name>-admin`。
- 源码和配置中没有旧的 `best-ts` / `@best-ts` 标识（`skills/` 和 `scripts/init-template.mjs` 已删除，lockfile 已重新生成）。
- `pnpm check` 和 `pnpm build` 退出码为 0；如运行 E2E，`pnpm test:e2e` 通过。
- 目标没有 `.git` 时已初始化 `main` 分支；原有 `.git` 未被删除。
