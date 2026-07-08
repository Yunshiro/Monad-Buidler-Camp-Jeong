# 小白从 0-1 上线一个留言板 DApp

> 一个简单的留言板 DApp。哪怕你是完全的代码小白，也可以照着这篇笔记上线你的第一个 DApp。

这篇笔记的目标不是讲完所有 Web3 开发知识，而是带你跑通最小闭环：

1. 写一个留言板智能合约
2. 用 Remix 编译和部署到 Monad 测试网
3. 用前端页面连接钱包、读取留言、发送留言
4. 把前端部署到 Vercel，得到一个可以分享的线上链接

## 最终效果

留言板 DApp 示例：https://message-board-ui.vercel.app

[留言板合约地址](https://testnet.monadvision.com/address/0x5407DA3398519b8E4fB6Ff96c46F36d2E1E85e40)：`0x5407DA3398519b8E4fB6Ff96c46F36d2E1E85e40`

合约代码 repo：https://github.com/Yunshiro/Monad-Buidler-Camp-Jeong/blob/main/source/messageboard/messageboard.sol

前端代码 repo：https://github.com/Yunshiro/message-board-ui

## 先理解整个流程

上线一个最小 DApp，其实只需要串起 4 个东西：

| 模块 | 你要做什么 | 产物 |
| --- | --- | --- |
| 钱包 | 安装 MetaMask、添加 Monad 测试网、领取测试币 | 可以支付部署和写留言的 gas |
| 合约 | 用 Solidity 写留言板逻辑 | `.sol` 合约文件 |
| 部署 | 用 Remix 编译并部署合约 | 合约地址 + ABI |
| 前端 | 用 wagmi 连接钱包并调用合约 | 一个网页 DApp |
| 上线 | 用 GitHub + Vercel 部署前端 | 可访问的线上链接 |

小白最容易漏掉的是：前端不只需要合约地址，还需要 ABI；钱包不只要安装，还要切到正确网络并有测试币。

## 前置准备

### 需要安装或打开的工具

- Vibe coding 工具：Claude Code + DeepSeek，也可以换成你顺手的 AI 编程工具
- Remix：用于编译和部署合约，https://remix.ethereum.org
- Node.js：前端项目运行环境，https://nodejs.org/zh-cn/download
- wagmi：前端连接钱包和合约的框架，https://wagmi.sh/react/getting-started
- MetaMask 钱包：https://metamask.io
- GitHub：存放前端代码，方便导入 Vercel
- Vercel：部署前端，https://vercel.com

### 钱包准备

1. 安装 MetaMask，并创建或导入钱包。
2. 添加 Monad 测试网。网络信息可能会更新，建议以官方文档为准：
   - Monad Testnet 网络信息：https://docs.monad.xyz/developer-essentials/testnets
   - 添加 Monad Testnet 到钱包：https://docs.monad.xyz/guides/add-monad-to-wallet/testnet
3. 领取测试币。测试币只用于测试网 gas，不是真钱。
4. 在 MetaMask 里确认当前网络已经切到 Monad Testnet。

> 不要用主钱包做测试。建议新建一个专门学习和测试的钱包地址。

### 本地环境检查

安装完 Node.js 后，在终端执行：

```bash
node -v
npm -v
```

只要能看到版本号，就说明本地前端环境基本没问题。

## 留言板合约开发

[MessageBoard 留言板合约解析](https://github.com/Yunshiro/Monad-Buidler-Camp-Jeong/blob/main/source/messageboard/MessageBoard%E5%90%88%E7%BA%A6%E8%A7%A3%E6%9E%90.md)

### 1. 让 AI 生成合约代码

我这里用 Claude Code + DeepSeek v4 pro 模型。使用什么工具都可以，你自己顺手就行。

可以直接把这个 prompt 发给 AI：

```text
我想写一个留言板功能的智能合约，用 Solidity 编写，编译器版本使用 0.8.34。

功能要求：
1. 可以写入留言，留言内容不能为空，长度最多 280 个字符
2. 可以读取留言总数
3. 可以根据索引读取单条留言
4. 可以分页读取留言
5. 留言需要保存作者地址、留言内容、时间戳
6. 写入留言时触发事件，方便前端或区块浏览器查看

请给我完整的合约代码，并用适合新手的中文注释解释每个函数。
```

![image.png](./image/1783304359928-35da1ed9-8670-4f84-a934-26f8e57ce6ad.png)

生成后先不要急着部署，重点检查 3 个地方：

- 文件顶部是否有 `// SPDX-License-Identifier: MIT`
- `pragma solidity` 的版本是否和你准备在 Remix 里选择的编译器版本一致
- 是否有写入函数和读取函数，例如 `writeMessage`、`getMessageCount`、`getMessage`、`getMessages`

### 2. 用 Remix 编译合约

1. 打开 https://remix.ethereum.org
2. 新建一个 `.sol` 文件，例如 `MessageBoard.sol`
3. 粘贴 AI 生成的合约代码
4. 打开左侧 Solidity Compiler
5. 选择和代码一致的编译器版本，我这里是 `0.8.34`
6. 点击 `Compile`

![截屏2026-07-08 19.29.07](./image/截屏2026-07-08 19.29.07.png)

如果编译失败，先把报错复制给 AI，让它只修复编译错误，不要重写整个合约。

可以用这个 prompt：

```text
我在 Remix 编译这个 Solidity 合约时报错了。请你只修复编译错误，不要改变原本的留言板功能。

报错信息：
{粘贴 Remix 的报错}

合约代码：
{粘贴当前合约代码}
```

### 3. 用 Remix 部署合约

1. 打开左侧 Deploy & Run Transactions
2. Environment 选择 `Injected Provider - MetaMask`
3. MetaMask 弹窗后，确认当前网络是 Monad Testnet
4. Contract 选择你的留言板合约
5. 点击 `Deploy`
6. 在 MetaMask 里确认交易

![截屏2026-07-08 19.31.37](./image/截屏2026-07-08 19.31.37.png)

部署成功后，Remix 下方会出现合约实例。你需要保存两个东西：

- 合约地址：前端调用合约时要用
- ABI：前端知道怎么调用合约函数时要用

ABI 在 Remix 的 Solidity Compiler 面板里可以复制，一般是一个 JSON 数组。

### 4. 部署后先在 Remix 测试

部署完成后，先不要急着写前端。先在 Remix 里测试合约是否正常：

1. 找到 `writeMessage`，输入一段留言，点击调用
2. 找到 `getMessageCount`，确认留言数量是否增加
3. 找到 `getMessage`，输入 `0`，确认能读到第一条留言
4. 找到 `getAllMessages` 或 `getMessages`，确认能读到留言列表

然后在测试网浏览器上查询合约和交易：

https://testnet.monadvision.com/address/0x5407DA3398519b8E4fB6Ff96c46F36d2E1E85e40

我的留言板合约留言，可以在这里查到。

## 前端开发

使用 wagmi 框架，安装文档：https://wagmi.sh/react/getting-started

### 1. 初始化项目

根据 wagmi 文档初始化项目：

```bash
npm create wagmi@latest
```

如果你不确定选项怎么选，可以优先选择 React / Vite 这类最常见的组合。创建完成后进入项目目录：

```bash
cd 你的项目目录
npm install
npm run dev
```

浏览器能打开本地预览页面，就说明前端项目跑起来了。

### 2. 让 AI 开发页面

用 Claude Code 打开你初始化好的前端项目目录，然后把合约地址、ABI、合约源码一起给 AI。

推荐 prompt：

```text
帮我开发一个留言板 DApp 前端页面，需要对接 Monad 测试网的合约。

功能要求：
1. 使用 wagmi 连接 MetaMask 钱包
2. 支持连接钱包、显示当前钱包地址
3. 支持读取留言总数
4. 支持展示留言列表，包含作者地址、留言内容、时间
5. 支持输入留言并调用 writeMessage 发送到链上
6. 发送交易时显示 loading 状态
7. 交易成功后自动刷新留言列表
8. 如果用户没有连接钱包，要提示先连接钱包
9. 如果用户网络不对，要提示切换到 Monad Testnet
10. 页面尽量简洁，适合新手演示

合约地址：
{这里替换成你自己部署出来的合约地址}

合约源码：
{这里粘贴你能通过编译的 .sol 文件}
```

如果 AI 没有主动配置 Monad Testnet，可以继续补一句：

```text
请帮我检查 wagmi 的 chain 配置，确保前端连接的是 Monad Testnet，并把合约地址和 ABI 单独放在一个清晰的位置，方便我以后替换。
```

### 3. 本地测试前端

开发完之后，可以直接在 AI 对话框里说：

```text
帮我启动这个项目，并告诉我本地预览地址。
```

打开预览后，按这个顺序测试：

1. 点击连接钱包
2. 确认 MetaMask 当前是 Monad Testnet
3. 页面能显示你的钱包地址
4. 页面能读取已有留言
5. 输入一条新留言并发送
6. MetaMask 弹出交易确认
7. 交易成功后，页面留言列表刷新
8. 到区块浏览器里确认刚刚的交易存在

![截屏2026-07-08 19.41.54](./image/截屏2026-07-08 19.41.54.png)

## 部署到 Vercel

使用 Vercel 部署，详细教程可以看：https://juejin.cn/post/7591309945511165952

### 1. 上传前端项目到 GitHub

在前端项目目录里初始化 Git 并上传到 GitHub。也可以直接使用 GitHub Desktop 或网页上传，对小白来说哪个顺手用哪个。

上传前检查一下：

- `node_modules` 不要上传
- 如果你用了 `.env` 文件，不要把私钥、助记词这类敏感信息放进去
- 这个留言板前端只需要公开的合约地址和 ABI，不需要任何私钥

### 2. 导入 Vercel

1. 打开 https://vercel.com
2. 使用 GitHub 登录
3. 点击 Add New Project
4. 选择你的前端仓库
5. Framework Preset 一般会自动识别
6. 点击 Deploy

部署完成后，Vercel 会给你一个线上地址。

![截屏2026-07-08 19.52.39](./image/截屏2026-07-08 19.52.39.png)

![截屏2026-07-08 19.53.46](./image/截屏2026-07-08 19.53.46.png)

![截屏2026-07-08 19.55.57](./image/截屏2026-07-08 19.55.57.png)

### 3. 上线后再测试一次

上线成功不代表 DApp 一定完整可用。用 Vercel 的线上地址再测试一遍：

1. 能打开页面
2. 能连接钱包
3. 能识别 Monad Testnet
4. 能读取旧留言
5. 能发送新留言
6. 刷新页面后留言还在
7. 手机浏览器或另一个浏览器也能正常打开