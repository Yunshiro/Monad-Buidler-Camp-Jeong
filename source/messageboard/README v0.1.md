# 留言板合约

> 合约源码 → 编译 → 部署 → 合约地址 → read / write 调用 → 区块浏览器验证


## 合约用处

合约源代码：[messageboard.sol](./messageboard.sol)

这个合约是一个简单留言板功能，包含以下几个函数：

### 写入函数

writeMessage(string calldata _content)：留言用的，传一个任意的字符串文本

### 读取函数

authorMessageCount：获取某个地址下的留言数量

getMessageCount()：获取总留言数

getMessage(uint256 _index)：根据索引查询留言信息，从0开始

getMessages(uint256 _start, uint256 _count)：分页查询，获取从索引开始的指定范围内的留言，为了防止一下子查太多

getAllMessages()：获取所有留言信息，

## 如何部署

使用Remix部署，首先编译源代码，然后连接metamask钱包，选择Monad Testnet网络，然后deploy完成部署

部署测试网：https://testnet.monadvision.com/

部署完成的合约地址：0x5407DA3398519b8E4fB6Ff96c46F36d2E1E85e40

## 如何交互

先使用writeMessage函数写入，部署之后在Remix上面可以直接调用运行

![留言板写入](./image/image1.png)

查询留言就使用getAllMessages函数获取全部留言板内容：

![留言板查询](./image/image2.png)

区块链浏览器验证：

我这个留言板合约的所有交易（留言）

![留言板写入](./image/image3.png)