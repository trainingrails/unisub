// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
// UniSub — USDC subscription service
contract UniSub {
    address public owner;
    string  public serviceName;
    uint256 public monthlyFee = 0.01 ether;
    mapping(address => uint256) public expiry;
    mapping(address => uint256) public totalPaid;
    uint256 public activeCount;
    event Subscribed(address indexed user, uint256 months, uint256 newExpiry);
    event FeeCollected(uint256 amount);
    constructor() { owner = msg.sender; serviceName = "UniSub"; }
    modifier onlyOwner() { require(msg.sender == owner, "Not owner"); _; }
    function subscribe(uint256 months) external payable {
        require(months >= 1 && months <= 12, "1-12 months");
        require(msg.value >= monthlyFee * months, "Insufficient USDC");
        uint256 start = expiry[msg.sender] > block.timestamp ? expiry[msg.sender] : block.timestamp;
        if (expiry[msg.sender] <= block.timestamp) activeCount++;
        expiry[msg.sender] = start + months * 30 days;
        totalPaid[msg.sender] += msg.value;
        emit Subscribed(msg.sender, months, expiry[msg.sender]);
    }
    function isActive(address user) external view returns (bool) { return block.timestamp < expiry[user]; }
    function daysLeft(address user) external view returns (uint256) {
        if (block.timestamp >= expiry[user]) return 0;
        return (expiry[user] - block.timestamp) / 1 days;
    }
    function setFee(uint256 fee) external onlyOwner { monthlyFee = fee; }
    function collect() external onlyOwner {
        emit FeeCollected(address(this).balance);
        payable(owner).transfer(address(this).balance);
    }
}