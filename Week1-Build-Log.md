# Week 1 Build Log：从 0 到 1 上线留言板 DApp

**时间：** 2026.07.06 - 2026.07.10  
**Builder：** Yunn  
**项目：** Monad Builder Camp

## 本周目标

Week 1 的目标是通过一个足够小、但流程完整的项目，跑通 Web3 DApp 从开发到上线的闭环。为此，我选择制作一个链上留言板：用户连接钱包后，可以读取历史留言，并将新留言写入 Monad Testnet。

相比一开始就做复杂功能，这周更重要的是理解一个 DApp 如何把钱包、智能合约、前端和部署环境真正连接起来。

## 本周完成内容

### 1. 开发留言板智能合约

使用 Solidity `0.8.34` 编写了 `MessageBoard` 合约，完成以下功能：

- 写入留言，并记录作者地址、留言内容和链上时间戳
- 限制留言不能为空且最长为 280 字符
- 查询留言总数和指定索引的单条留言
- 支持分页读取及一次性读取留言
- 统计每个地址的留言数量
- 写入时触发 `MessageWritten` 事件，方便前端和区块浏览器查询

合约源码：[source/messageboard/messageboard.sol](./source/messageboard/messageboard.sol)

### 2. 部署并验证合约

在 Remix 中完成合约编译，通过 MetaMask 连接 Monad Testnet，随后部署合约并测试读写功能。部署后保存了前端交互所需的合约地址和 ABI，并在区块浏览器中验证交易。

- 合约地址：`0x5407DA3398519b8E4fB6Ff96c46F36d2E1E85e40`
- 区块浏览器：[查看合约与交易](https://testnet.monadvision.com/address/0x5407DA3398519b8E4fB6Ff96c46F36d2E1E85e40)

### 3. 完成 DApp 前端

使用 React 和 wagmi 开发留言板前端，将页面与已经部署的合约连接起来，实现了：

- 连接 MetaMask 并展示当前钱包地址
- 检查并连接 Monad Testnet
- 从链上读取和展示留言列表
- 调用 `writeMessage` 提交新留言
- 展示交易等待状态，并在成功后刷新列表

![留言板 DApp 前端预览](./notes/image/截屏2026-07-08%2019.41.54.png)

### 4. 部署线上版本

将前端代码上传至 GitHub，并通过 Vercel 完成线上部署。上线后重新测试了连接钱包、读取留言、发送交易和刷新数据，确认 DApp 可以通过公开链接访问和使用。

- DApp：[https://message-board-ui.vercel.app](https://message-board-ui.vercel.app)
- 前端仓库：[Yunshiro/message-board-ui](https://github.com/Yunshiro/message-board-ui)

### 5. 参与周五例会分享

周五例会上，我以「小白从 0-1 上线一个留言板 DApp」为主题进行了分享，介绍了从钱包准备、合约编写、Remix 部署、前端交互到 Vercel 上线的完整过程，同时整理了适合新手的排错思路。

分享中重点总结了三个经验：

1. 合约部署后一定要保存正确的合约地址和 ABI。
2. Remix、前端本地环境和线上版本都需要分别完成读写自测。
3. 第一周不必追求复杂功能，先获得一个最小产品的闭环感更重要。

分享材料：[notes/ppt/index.html](./notes/ppt/index.html)

## 遇到的问题与解决方式

### 前端页面能打开，但不等于 DApp 已经可用

只有 UI 还不够，必须保证合约地址、ABI 和 Chain 配置完全一致。我将这三项单独检查，并通过真实的钱包签名和链上交易验证前端确实调用了目标合约。

### 读操作正常，写操作可能失败

读取合约通常不需要支付 gas，而写入留言需要测试币并由钱包确认交易。排查时重点检查钱包是否连接、网络是否为 Monad Testnet，以及账户是否有足够的测试币。

### 本地运行成功，不代表线上部署成功

在 Vercel 部署前先检查本地构建，部署完成后再从线上地址完整测试一次，避免出现页面已上线但钱包或合约交互不可用的情况。

## 本周收获

这周最大的收获不是单独学会了某一个工具，而是理解了最小 DApp 的三层结构：合约层负责保存链上状态，连接层通过合约地址、ABI 和网络配置建立通信，前端层负责钱包连接和用户交互。

我也更清楚地认识到，AI 可以帮助生成合约和前端代码，但不能代替验证。版本、函数边界、网络、gas 和部署结果仍然需要逐项检查。一个真正可访问、可连接、可写入的线上 DApp，比停留在本地的 Demo 更有价值。

## 下周计划

- 继续学习 Solidity 和合约安全基础
- 尝试使用 Hardhat 或 Foundry 建立更规范的开发与测试流程
- 在留言板之外挑战交互更复杂的链上应用，并开始推进链上五子棋的需求设计
- 保持每周记录、复盘和例会分享

## 相关资料

- [小白从 0-1 上线一个留言板 DApp](./notes/小白从0-1上线一个留言板dapp.md)
- [MessageBoard 合约解析](./source/messageboard/MessageBoard合约解析.md)
- [留言板合约部署与交互记录](./source/messageboard/README%20v0.1.md)
