// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts-upgradeable/token/ERC1155/ERC1155Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts/utils/Strings.sol";

contract unlockGate is Initializable, ERC1155Upgradeable, OwnableUpgradeable, UUPSUpgradeable {

    string public name;
    string public symbol;
    string public baseURI;

    uint256 public mintPrice;
    uint256 public maxTokenId;

    mapping(uint256 => uint256) public totalSupply;
    mapping(address => mapping(uint256 => uint256)) public visitCount;

    event Minted(address indexed to, uint256 indexed tokenId);
    event PageVisited(address indexed visitor, uint256 indexed tokenId, uint256 totalVisits);
    event BaseURIUpdated(string newURI);
    event MintPriceUpdated(uint256 oldPrice, uint256 newPrice);
    event MaxTokenIdUpdated(uint256 oldMax, uint256 newMax);
    event ContractUpgraded(address indexed newImplementation);
    event Withdrawn(address indexed to, uint256 amount);

    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    function initialize(
        string memory _baseURI,
        uint256 _maxTokenId,
        uint256 _mintPrice,
        address _initialOwner
    ) public initializer {
        __ERC1155_init(_baseURI);
        __Ownable_init(_initialOwner);

        baseURI    = _baseURI;
        name       = "SpeedGate";
        symbol     = "SGT";
        maxTokenId = _maxTokenId;
        mintPrice  = _mintPrice;
    }

    // ── Metadata ──────────────────────────────────────────

    function uri(uint256 tokenId) public view override returns (string memory) {
        return string(abi.encodePacked(baseURI, Strings.toString(tokenId)));
    }

    // ── Visit Tracking ────────────────────────────────────

    function recordVisit(uint256 tokenId) external {
        require(balanceOf(msg.sender, tokenId) > 0, "Must own this token");
        visitCount[msg.sender][tokenId]++;
        emit PageVisited(msg.sender, tokenId, visitCount[msg.sender][tokenId]);
    }

    // ── Mint ──────────────────────────────────────────────

    function mint(uint256 tokenId) external payable {
        require(tokenId <= maxTokenId, "Invalid token ID");
        require(msg.value >= mintPrice, "Insufficient payment");
        require(balanceOf(msg.sender, tokenId) == 0, "Already minted");

        totalSupply[tokenId]++;
        _mint(msg.sender, tokenId, 1, "");

        if (msg.value > mintPrice) {
            payable(msg.sender).transfer(msg.value - mintPrice);
        }

        emit Minted(msg.sender, tokenId);
    }

    // ── Admin ─────────────────────────────────────────────

    function setBaseURI(string memory _newURI) external onlyOwner {
        baseURI = _newURI;
        emit BaseURIUpdated(_newURI);
    }

    function setMintPrice(uint256 _price) external onlyOwner {
        emit MintPriceUpdated(mintPrice, _price);
        mintPrice = _price;
    }

    function setMaxTokenId(uint256 _max) external onlyOwner {
        emit MaxTokenIdUpdated(maxTokenId, _max);
        maxTokenId = _max;
    }

    function withdraw() external onlyOwner {
        uint256 bal = address(this).balance;
        (bool ok, ) = payable(owner()).call{value: bal}("");
        require(ok, "Withdraw failed");
        emit Withdrawn(owner(), bal);
    }

    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {
        emit ContractUpgraded(newImplementation);
    }
}