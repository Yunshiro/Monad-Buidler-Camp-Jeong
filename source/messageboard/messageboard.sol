// SPDX-License-Identifier: MIT
pragma solidity ^0.8.34;

/**
 * @title MessageBoard
 * @notice 一个简单的留言板智能合约，支持写入留言和读取留言
 */
contract MessageBoard {
    // ============ 数据结构 ============

    /// @notice 单条留言的结构
    /// @param author 留言者地址
    /// @param content 留言内容
    /// @param timestamp 留言时间戳
    struct Message {
        address author;
        string content;
        uint256 timestamp;
    }

    // ============ 状态变量 ============

    /// @notice 存储所有留言的数组
    Message[] private messages;

    /// @notice 记录每个地址的留言数量
    mapping(address => uint256) public authorMessageCount;

    // ============ 事件 ============

    /// @notice 新留言写入时触发
    /// @param author 留言者地址
    /// @param index 留言在数组中的索引
    /// @param content 留言内容
    /// @param timestamp 留言时间（Unix 时间戳）
    event MessageWritten(
        address indexed author,
        uint256 indexed index,
        string content,
        uint256 timestamp
    );

    // ============ 写入函数 ============

    /**
     * @notice 写入一条留言
     * @dev 留言内容不能为空
     * @param _content 留言内容
     */
    function writeMessage(string calldata _content) external {
        require(bytes(_content).length > 0, "MessageBoard: content cannot be empty");
        require(bytes(_content).length <= 280, "MessageBoard: content too long (max 280 chars)");

        uint256 index = messages.length;

        messages.push(Message({
            author: msg.sender,
            content: _content,
            timestamp: block.timestamp
        }));

        authorMessageCount[msg.sender]++;

        emit MessageWritten(msg.sender, index, _content, block.timestamp);
    }

    // ============ 读取函数 ============

    /**
     * @notice 获取留言总数
     * @return 当前留言的总条数
     */
    function getMessageCount() external view returns (uint256) {
        return messages.length;
    }

    /**
     * @notice 根据索引读取单条留言
     * @param _index 留言的索引（从 0 开始）
     * @return author 留言者地址
     * @return content 留言内容
     * @return timestamp 留言时间戳
     */
    function getMessage(uint256 _index)
        external
        view
        returns (address author, string memory content, uint256 timestamp)
    {
        require(_index < messages.length, "MessageBoard: index out of bounds");

        Message storage message = messages[_index];
        return (message.author, message.content, message.timestamp);
    }

    /**
     * @notice 分页读取留言（返回指定范围内的留言）
     * @dev start 和 count 会自动修正边界，避免越界
     * @param _start 起始索引（从 0 开始）
     * @param _count 需要读取的留言数量
     * @return result 包含指定范围内留言的数组
     */
    function getMessages(uint256 _start, uint256 _count)
        external
        view
        returns (Message[] memory result)
    {
        uint256 total = messages.length;
        if (_start >= total) {
            return new Message[](0);
        }

        // 修正越界：实际返回数量不超过剩余留言数
        uint256 end = _start + _count;
        if (end > total) {
            end = total;
        }
        uint256 actualCount = end - _start;

        result = new Message[](actualCount);
        for (uint256 i = 0; i < actualCount; i++) {
            result[i] = messages[_start + i];
        }

        return result;
    }

    /**
     * @notice 获取所有留言（一次性返回全部）
     * @dev 仅适用于留言数量较少的情况，数量过大时请使用分页查询 getMessages
     * @return 包含所有留言的数组
     */
    function getAllMessages() external view returns (Message[] memory) {
        return messages;
    }
}
