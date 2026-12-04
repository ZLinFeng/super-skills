---
name: ts-template
description: 使用 ZLinFeng/ts-template 初始化 TS / TypeScript 项目，生成 pnpm 全栈 workspace。适用于「初始化一个 ts 项目」「以当前目录或仓库为根目录初始化 TypeScript 项目」、新建 TypeScript 全栈项目及明确指定 ts-template 的请求。明确要求最小项目、单包、其他脚手架，或仅给已有项目添加 TypeScript 时，按请求指定的范围处理。
---

# 从 ts-template 初始化 TypeScript 项目

将泛指「初始化 TS / TypeScript 项目」视为新项目请求。用户未指定其他结构或脚手架时，使用下述固定模板。例如「以当前项目作为根目录，初始化为一个 ts 项目」的目标是当前目录。先按初始化流程检查目标目录，非空时等用户确认处理方式后再写入。

本 skill 只使用一个固定模板：<https://github.com/ZLinFeng/ts-template>（`main` 分支）。模板是 pnpm workspace 全栈项目，固定包含 `apps/web`（React、Vite、shadcn/ui、Tailwind CSS）、`apps/api`（Fastify、SQLite）、`apps/admin`（Commander）和 `packages/shared`（TypeBox schema、类型和 HTTP 客户端），并带 `deploy/` 与 `e2e/`。不提供 apps/packages 子集、Node.js 或 TypeScript 版本选择；这些由模板仓库决定。需要不同组合时，如实说明本 skill 不支持，不要静默裁剪模板。

## 前置条件

在运行初始化的机器上检查：

- `node --version`：需要 **24.15.0 或更高版本**（模板的 `engines.node`；`.nvmrc` 为 24）。
- `pnpm --version`：需要 **11.20.0**（模板的 `packageManager`）。
- `git --version` 可用。
- 能访问 GitHub 和 npm registry，因为后续要 `git clone` 和 `pnpm install`。

缺少 Node.js / pnpm，或版本不符合时，按服务器系统运行对应安装脚本（将 `<skill-dir>` 替换为技能目录的实际路径）：

- **macOS / Linux（glibc，x64 / ARM64）**：运行 `bash "<skill-dir>/scripts/install-prerequisites.sh"`，再在运行初始化命令的 shell 中执行 `export PATH="$HOME/.local/share/ts-template/bin:$PATH"`。
- **Windows（x64 / ARM64，PowerShell）**：运行 `& '<skill-dir>\scripts\install-prerequisites.ps1'`。若后续命令在新会话中执行，先运行 `$env:Path = "$env:LOCALAPPDATA\ts-template;$env:Path"`。若 PowerShell 阻止 `pnpm.ps1`，可用 `pnpm.cmd --version` 检查 npm 安装的 pnpm。

安装脚本只安装到当前用户目录，不需要管理员权限，也不安装项目依赖；需要时会安装 Node.js 24.22.3 和 pnpm 11.20.0，并优先使用固定版本。`git` 不由脚本安装。安装后重新检查 Node.js 和 pnpm，确认可用再继续。

## 用户交互

- 需要用户作决定时，优先使用当前 Agent **实际提供的**提问/选择工具，让客户端展示单选或多选；按该工具的真实参数调用，不假设特定工具一定存在。OpenCode 可用时使用 `question`；其他 Agent（包括 DSH）依据当前可用工具及客户端能力处理。
- Pi 的 skill 本身不能注册交互工具。只有当前会话实际加载了支持选择的工具或扩展时才调用；不要假装普通文本是 TUI，也不要通过 `bash` 运行交互式提示来抢占终端或等待 stdin。
- 没有合适工具、客户端不支持、工具不可用或返回错误时，在对话中列出编号选项，标明单选/多选，允许用户回复编号或自由文本并等待回答。取消、关闭、超时或未回答都不是确认；暂停或询问下一步，不使用默认答案继续。
- 用户已明确的信息直接沿用，只问缺失项；推荐项明确标注而非静默选择。需要名称、路径或 scope 时允许文本输入。覆盖、清空、删除前必须得到明确确认。

## 初始化流程

1. **先检查目标目录。** 默认使用当前目录；若用户指定了路径，则检查指定目录。目标是文件或符号链接时，请用户另选目录。检查时包括隐藏文件，但仅有 `.git` 视为空。目录为空或尚不存在则继续；若非空，先展示绝对路径和现有内容，再请用户选择：
   - **退出**：不修改任何文件。
   - **覆盖式创建**：只覆盖与模板同路径的文件，保留其他内容和目标原有的 `.git`。
   - **清空后创建**：清空目录内容，但保留目标目录本身和 `.git`。

   用户未选择就暂停，不默认覆盖或删除。确定继续后，再完成前置条件检查。记录目标是否已有 `.git`，后续保留它并跳过 `git init`。覆盖或清理前复查目标；若内容有变化，暂停并重新确认。不得在文件系统根目录或用户主目录执行覆盖或清理。

2. **确认项目信息并克隆模板。** 模板固定，不再询问用途、模板、apps/packages 或 Node.js / TypeScript 版本。只补问缺失的身份信息（下面的 `$TARGET` 使用绝对路径，其余变量是已确认的参数值）：
   - `name`：小写 kebab-case，默认取目标目录名（目录名不符合规则时请用户另填）；只能以字母开头、由小写字母/数字/连字符组成，最长 214 字符，不能是 `node_modules`，也不能包含子串 `best-ts`（模板脚本的替换顺序会二次替换，导致自检失败）。
   - `scope`：npm scope，默认 `@<name>`；必须以 `@` 开头且为小写，最长 214 字符，例如 `@acme`。内部包会变成 `@acme/api`、`@acme/web`、`@acme/admin`、`@acme/shared`。scope 也不能包含 `best-ts` 子串。
   - `display-name`：人类可读名称，默认把 kebab-case 转成 Title Case，例如 `Acme App`；最长 80 字符，不能包含控制字符、换行、`<` / `>`、`best-ts` 或 `Best TS Template`（残留自检会失败）。

   `name` 会影响根包名、镜像名前缀、Compose 项目名、K8s namespace 和 `<name>-admin` CLI；`scope` 影响四个内部包名；`display-name` 当前只影响 README 标题（Web 的 `<title>` 和页面标题仍是模板里的「任务清单」，不要声称脚本已改）。若用户要求只保留部分应用或使用其他版本，说明本模板不支持这些选项，并询问是否仍创建完整模板；不要静默替换或裁剪。

   目标不存在、或为空目录且没有 `.git` 时，直接克隆到目标；父目录不存在时先创建：

   ```sh
   mkdir -p "$(dirname "$TARGET")"
   git clone --depth 1 --single-branch --branch main \
     https://github.com/ZLinFeng/ts-template.git "$TARGET"
   ```

   克隆后先确认来源和提交，再删除模板的 `.git`，避免新项目指向模板仓库：

   ```sh
   git -C "$TARGET" remote get-url origin
   TEMPLATE_COMMIT=$(git -C "$TARGET" rev-parse HEAD)
   rm -rf "$TARGET/.git"
   ```

   `remote get-url origin` 不是上述模板地址时停止，不运行模板脚本。克隆失败时保留现场并报告路径，不要继续执行改名或安装；也不要为了重试而擅自删除已有内容。

   目标非空（用户选择覆盖或清空）或目标只有 `.git` 时，**不要**直接克隆到目标，也不要删除目标原有 `.git`。先克隆到临时目录：

   ```sh
   STAGE="$(mktemp -d)/ts-template"
   git clone --depth 1 --single-branch --branch main \
     https://github.com/ZLinFeng/ts-template.git "$STAGE"
   git -C "$STAGE" remote get-url origin
   TEMPLATE_COMMIT=$(git -C "$STAGE" rev-parse HEAD)
   rm -rf "$STAGE/.git"
   ```

   后续在 `$STAGE` 中改名，再按第 1 步选择复制到目标。Windows PowerShell 使用 `$env:TEMP`、`Remove-Item` 等等价命令；不要对非空目标直接 `git clone` 或用 `rm -rf` 清空。

   检查实际克隆目录（`$TARGET` 或 `$STAGE`）中的 `scripts/init-template.mjs` 存在且是普通文件，然后进入第 3 步。

3. **运行模板自带的改名脚本。** 在克隆目录中先预演，再正式执行；不要手工批量替换 `package.json`、import 或部署配置：

   ```sh
   cd "$TARGET"   # 使用临时目录时改为 cd "$STAGE"
   node scripts/init-template.mjs \
     --name "$NAME" --scope "$SCOPE" --display-name "$DISPLAY_NAME" --dry-run
   node scripts/init-template.mjs \
     --name "$NAME" --scope "$SCOPE" --display-name "$DISPLAY_NAME"
   ```

   命令参数正确引用；名称含空格或 shell 特殊字符时按实际 shell 规则转义，不要把用户输入直接拼进未加引号的命令。

   预演会列出将修改的文件；确认没有意外路径后再正式执行。脚本会按“先长后短”的顺序替换模板身份，并自检根包名、四个 `@scope/*` 包名、`<name>-admin` bin、`build:bin` 输出和残留标识。任何一步非零退出都停止后续步骤，保留现场并报告错误和路径；不要用 `--force` 掩盖问题，也不要在生成的项目里手工打补丁。

   改名成功后删除生成器，避免新项目继续携带模板生成工具：

   ```sh
   rm -rf skills scripts/init-template.mjs
   ```

   必须保留 `scripts/check-app.mjs`，各应用的 `build` 和 `check:fix` 仍会使用它。

   在临时目录中改名时，先删除生成器，再按第 1 步的选择复制：
   - **覆盖式创建**：对比临时目录和目标，列出将被覆盖的路径；用户明确确认后才复制新增文件并覆盖已确认的文件。保留目标原有 `.git` 和无关文件；遇到符号链接或文件/目录同名冲突时暂停，不强行替换。
   - **清空后创建**：列出目标绝对路径和待删除项；用户明确确认后才清理。清理时保留目标目录本身和 `.git`，然后把临时目录的内容（包括隐藏文件）复制过去。复制完成后可以删除临时目录。

4. **安装依赖并验证。** 在目标目录中执行：

   ```sh
   cd "$TARGET"
   pnpm install --no-frozen-lockfile
   pnpm install --frozen-lockfile
   pnpm check
   pnpm build
   ```

   第一次 `pnpm install` 必须使用 `--no-frozen-lockfile`：改名脚本跳过 `pnpm-lock.yaml`，lockfile 里仍是旧的 `@best-ts/*` specifier；安装后会重新生成，再用 `--frozen-lockfile` 验证。`pnpm check` 包含 Prettier、Oxlint、TypeScript 类型检查和 Vitest；`pnpm build` 构建所有 workspace 模块。注意各应用的 `build` 会先运行 `check:fix`，可能格式化或修复文件，这是模板的预期行为。

   如果用户明确要求只克隆和改名、不安装依赖，可以跳过本节，但必须在报告中说明：lockfile 仍含旧 specifier，项目尚未 check/build，下一步需要运行 `pnpm install --no-frozen-lockfile`。

   只有用户明确要求时才运行 E2E；它需要下载 Chromium，耗时且依赖网络：

   ```sh
   pnpm exec playwright install chromium
   pnpm test:e2e
   ```

   如果目标原先没有 `.git`，在验证成功后初始化一个新仓库；不要自动提交、配置 remote 或 push：

   ```sh
   git init -b main
   ```

   不要自动启动 `pnpm dev`，不要安装 Bun，也不要构建 Docker 镜像或 Admin 二进制，除非用户明确要求。

5. **报告结果。** 说明目标绝对路径、`name` / `scope` / `display-name`、模板地址和 `TEMPLATE_COMMIT`、固定技术栈、实际检查到的 Node.js / pnpm 版本，以及 clone、dry-run、改名、清理生成器、依赖安装、`pnpm check`、`pnpm build`、E2E、git 初始化的实际结果。未执行的步骤要明确说明。最后给出 `git status` 状态和下一步命令，例如：

   ```sh
   cd <target>
   pnpm dev
   pnpm admin --help
   ```

   如果 `display-name` 没有改变 Web 页面标题，要在报告中说明这是当前模板的行为，而不是遗漏。模板结构、改名脚本的精确行为和版本依据见 `references/template.md`。

本 skill 只负责初始化项目，不负责部署、CI 配置或应用间集成；不要使用 `sudo`，不要自动提交、配置 remote 或 push，也不要修改模板的部署配置，除非用户明确要求。
