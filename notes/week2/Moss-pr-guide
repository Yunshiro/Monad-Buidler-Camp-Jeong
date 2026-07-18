# Moss PR 提交指南

> 适用于 [nishuzumi/moss](https://github.com/nishuzumi/moss)。权威依据：`CONTRIBUTING.md`、`CONTEXT.md`、`AGENTS.md` 与 `docs/adr/` 下的现行 ADR。本指南是操作性摘要，与上述文件冲突时以仓库文件为准。

## 0. 准备工作

- 环境：**Node ≥ 22，pnpm 11**。
- 动手前先读：`AGENTS.md`、`CONTEXT.md`，以及与你改动区域相关的所有现行 ADR（`docs/adr/`）。ADR 描述的架构就是需求，不是参考意见。
- 受欢迎的贡献方向：
  1. 新的 Protocol 包、Capability 或 Query；
  2. 可运行的教程、示例与文档；
  3. Bug 修复、安全检查、聚焦的 core 改进。

```bash
pnpm install
pnpm build       # 必须先 build：跨包类型声明通过 dist 解析
pnpm typecheck
pnpm lint
pnpm test        # 含 Monad 主网 live E2E（Moss 只模拟，免费且无需私钥）
# 离线环境用 pnpm test:offline，并在 PR 里说明跳过了 live 检查
```

## 1. 分支与提交

- 从 `main` 拉分支。
- 提交信息用 Conventional Commits 风格：`feat(kuru): ...`、`fix: ...`、`docs: ...`。
- **不要为未提交过的中间设计保留兼容层**：重构取代了它就整体替换——不留别名、re-export、deprecation shim。兼容义务从第一个发布该内容的 commit 才开始。
- 同一个 PR 内保持源代码、测试、文档、示例一致；删除被取代的代码和文档，而不是标记废弃。

## 2. 架构红线（违反会被直接拒绝）

- **包边界**：`core` 拥有框架契约；`simulator` 拥有 trace 与有序 Change 提取；`erc` 拥有无地址的标准语义；`system` 拥有 Monad Runtime 和已验证的官方常量；`protocols/*` 拥有协议语义与部署信息；`mcp-server` 只做传输与组装。
- **Protocol 自描述**：顶层导出 `@Protocol` 装饰类，依赖显式声明并注入。禁止 import 时注册、独立注册对象、未类型化 Handle、装饰 Protocol 继承。
- **Capability 树**：每个 Capability 恰好拥有一个直接 TransactionNode 和一个纯函数、强类型的 Receipt 解析器；更多交易来自嵌套 Capability；只有 core 负责校验和深度优先展平。
- **证据不可推测**：模拟产出的 Event/原生转账 Changes 的身份、数量、顺序必须精确保留。禁止推断或重建证据、近似排序、Warning 后继续执行、Receipt 解析器读外部状态。
- **仅 Monad 主网**（chain ID 143）：禁止每链映射或在 Protocol 元数据/地址常量/节点里重复链 ID；由 Runtime 拒绝链 ID 不是 143 的 RPC。
- **ABI 不许手写**（ADR 0007）：必须走 forge 编译、explorer 或 vendored（`update:abis` 脚本）三种来源之一，且来源链可验证。
- **固定地址须验证**：加入 `@themoss/system` 的官方地址必须引用权威来源，并带链上 bytecode 检查；代币常量还要校验元数据。
- Foundry 相关：`forge init` / `forge install` 必须加 `--no-git`，CI 会拒绝任何 git submodule。

## 3. 类型契约要求

- 导出的 TypeScript 类型、推断、字面量补全都是公共 API；运行时校验不能替代编译期契约。
- 改动导出泛型或装饰器契约的 PR 必须附**双向编译期 fixture**：合法用法能编译且推断类型正确，非法用法用 `@ts-expect-error` 拒绝。禁止用 `any`、宽 cast、退化的 `string` 让 fixture 蒙混过关。
- 每个 Capability/Query 参数都是 `{ type, description }`：`type` 是可复用、与上下文无关的 Zod 值契约（只描述表示形式、单位、换算、约束、示例）；`description` 单独说明该字段在此方法中的用途。两者缺一或耦合都会被拒。

## 4. 验证与 changeset

- 按顺序本地跑通：`pnpm lint` → `pnpm build` → `pnpm typecheck` → `pnpm test`。
- 面向用户的包改动需要 changeset：`pnpm changeset`，生成的文件随 PR 提交。
- CI（lint、build、typecheck、test 含主网 E2E）必须全绿。

## 5. 填写 PR（模板见 `.github/PULL_REQUEST_TEMPLATE.md`）

- **What and why**：改了什么、解决什么用户或 Protocol 问题，关联 issue。
- **Type of change**：勾选类别（Protocol / Core / Bug fix / Docs / Tooling）。
- **Framework and package impact**：公共类型、包边界、Capability 树、Change/Receipt 行为的影响，没有就写 "none"。
- **Verification**：勾选四个命令 + changeset + 文档一致性。
- **Evidence**：贴关键输出、结构化 Receipt Outcome、截图或复现步骤。

## 6. 新增 Protocol 的 Definition of Done

从 [`packages/protocols/_template`](../packages/protocols/_template) 起步，读 `docs/protocol-onboarding.md`，逐项满足：

- [ ] 顶层导出自描述 `@Protocol` 类；无独立注册对象、无 import 时注册
- [ ] 依赖显式声明并注入到类型化实例字段；跨 Protocol 写用注入的 Capability，读用注入的 Query
- [ ] 每个参数是 `{ type, description }`（可复用 Zod 值契约 + 方法内字段用途）
- [ ] `load` 生成的 JSON Schema 分开保留 type 描述与 field 描述
- [ ] 每个 Capability 恰好一个直接 TransactionNode、恰好命名一个类型化 Receipt 解析器
- [ ] Receipt 解析器为纯函数，只接收单笔成功交易的不可变有序 Changes，返回结构化 Outcome 与精确有序覆盖
- [ ] 正向 + `@ts-expect-error` 反向 fixture 覆盖装饰器推断、参数推断、Receipt 名补全
- [ ] Registry 运行时检查拒绝非法元数据、缺失依赖、错误 Receipt 绑定、畸形 Capability 树
- [ ] 每个 ABI 来源可查、符合 ADR 0007；vendored 生成使用完整上游 artifact
- [ ] 每个固定地址引用权威来源并检查已部署 bytecode；代币常量校验元数据
- [ ] 一条 Monad 主网 live 模拟测试证明 happy path 零 Warning、Receipt 精确覆盖
- [ ] 新增 Protocol 只改自己的包和显式的应用组装根

## 7. 其他

- **安全漏洞**不要开公开 issue，走 GitHub 私密漏洞报告。
- 工具链别硬碰：vitest 锁 3.x（vite 8 的 oxc 不降级 stage-3 装饰器）、TypeScript 锁 5.9（tsup dts 不支持 TS 6）、不要开 `experimentalDecorators`；依赖有 `minimumReleaseAge: 1440` 供应链保护，发布不满一天的版本会被拒。
