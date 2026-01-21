// SPDX-License-Identifier: MIT
pragma solidity ^0.8.13;

contract TokenizedBonds {
    struct Bond {
        string projectName;
        uint256 price;
        uint256 maturityDate;
        uint256 payoutAmount;
        uint256 totalSupply;
        uint256 sold;
        bool active;
    }
    
    mapping(uint256 => Bond) public bonds;
    mapping(uint256 => mapping(address => uint256)) public bondHoldings;
    mapping(address => bool) public issuers;
    
    uint256 public nextBondId = 1;
    address public owner;
    
    event BondCreated(uint256 indexed bondId, string projectName, uint256 price, uint256 maturityDate);
    event BondPurchased(uint256 indexed bondId, address indexed buyer, uint256 amount);
    event BondRedeemed(uint256 indexed bondId, address indexed holder, uint256 payout);
    
    modifier onlyOwner() {
        require(msg.sender == owner, "Not owner");
        _;
    }
    
    modifier onlyIssuer() {
        require(issuers[msg.sender] || msg.sender == owner, "Not authorized issuer");
        _;
    }
    
    constructor() {
        owner = msg.sender;
        issuers[msg.sender] = true;
    }
    
    function addIssuer(address issuer) external onlyOwner {
        issuers[issuer] = true;
    }
    
    function createBond(
        string memory projectName,
        uint256 price,
        uint256 maturityDays,
        uint256 payoutAmount,
        uint256 totalSupply
    ) external onlyIssuer {
        require(price > 0 && payoutAmount > price, "Invalid pricing");
        
        bonds[nextBondId] = Bond({
            projectName: projectName,
            price: price,
            maturityDate: block.timestamp + (maturityDays * 1 days),
            payoutAmount: payoutAmount,
            totalSupply: totalSupply,
            sold: 0,
            active: true
        });
        
        emit BondCreated(nextBondId, projectName, price, bonds[nextBondId].maturityDate);
        nextBondId++;
    }
    
    function buyBond(uint256 bondId, uint256 amount) external payable {
        Bond storage bond = bonds[bondId];
        require(bond.active, "Bond not active");
        require(bond.sold + amount <= bond.totalSupply, "Insufficient supply");
        require(msg.value == bond.price * amount, "Incorrect payment");
        
        bond.sold += amount;
        bondHoldings[bondId][msg.sender] += amount;
        
        emit BondPurchased(bondId, msg.sender, amount);
    }
    
    function redeemBond(uint256 bondId) external {
        Bond storage bond = bonds[bondId];
        require(block.timestamp >= bond.maturityDate, "Bond not matured");
        
        uint256 holdings = bondHoldings[bondId][msg.sender];
        require(holdings > 0, "No bonds to redeem");
        
        uint256 payout = holdings * bond.payoutAmount;
        bondHoldings[bondId][msg.sender] = 0;
        
        (bool success, ) = msg.sender.call{value: payout}("");
        require(success, "Payout failed");
        
        emit BondRedeemed(bondId, msg.sender, payout);
    }
    
    function fundBond(uint256 bondId) external payable onlyIssuer {
        require(bonds[bondId].active, "Bond not active");
    }
    
    function getBondInfo(uint256 bondId) external view returns (Bond memory) {
        return bonds[bondId];
    }
    
    function getUserBonds(address user, uint256 bondId) external view returns (uint256) {
        return bondHoldings[bondId][user];
    }
}
