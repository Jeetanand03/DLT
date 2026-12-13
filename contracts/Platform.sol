// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/utils/SafeERC20.sol";
import "@openzeppelin/contracts/token/ERC1155/ERC1155.sol";
import "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
contract Cash is ERC20 {
 address public immutable issuer; mapping(address=>bool) public frozen; mapping(bytes32=>bool) public processed;
 constructor() ERC20("Demo INR","INRC") {issuer=msg.sender;}
 modifier onlyIssuer(){require(msg.sender==issuer,"issuer only");_;}
 function freeze(address a,bool b) external onlyIssuer {frozen[a]=b;}
 function mint(address a,uint256 n,bytes32 ref) external onlyIssuer {require(!processed[ref],"duplicate");processed[ref]=true;_mint(a,n);}
 function burn(address a,uint256 n,bytes32 ref) external onlyIssuer {require(!processed[ref],"duplicate");processed[ref]=true;_spendAllowance(a,msg.sender,n);_burn(a,n);}
 function _update(address a,address b,uint256 n) internal override {require(!frozen[a]&&!frozen[b],"frozen");super._update(a,b,n);}
}
contract Land is ERC1155 {
 address public immutable firm; uint256 public count; mapping(uint256=>uint256) public supply; mapping(uint256=>string) public names; mapping(uint256=>uint256) public redemptionPrice;
 constructor() ERC1155(""){firm=msg.sender;}
 function issue(string calldata name,uint256 n,uint256 price) external {require(msg.sender==firm && n>0,"invalid issue");uint256 id=++count;names[id]=name;supply[id]=n;redemptionPrice[id]=price;_mint(firm,id,n,"");}
}
contract Market is ReentrancyGuard {
 using SafeERC20 for IERC20; Land public immutable land; IERC20 public immutable cash; address public immutable firm; uint256 public count; bool public freeMode=true;
 struct Listing {address seller;uint256 id;uint256 remaining;uint256 price;}
 mapping(uint256=>Listing) public listings;
 event Trade(uint256 indexed listing,address indexed buyer,uint256 quantity,uint256 payment);
 event Redeemed(address indexed investor,uint256 id,uint256 quantity,uint256 payment);
 constructor(Land l,IERC20 c){land=l;cash=c;firm=l.firm();}
 function setPaid() external {require(msg.sender==firm,"firm only");freeMode=false;}
 function list(uint256 id,uint256 n,uint256 price) external {require(n>0&&land.balanceOf(msg.sender,id)>=n,"invalid quantity");listings[++count]=Listing(msg.sender,id,n,price);}
 function cancel(uint256 k) external {require(listings[k].seller==msg.sender,"seller only");listings[k].remaining=0;}
 function buy(uint256 k,uint256 n) external nonReentrant {Listing storage l=listings[k];require(n>0&&n<=l.remaining&&l.seller!=msg.sender,"invalid purchase");uint256 p=freeMode?0:l.price*n;require(freeMode||p>0,"price required");l.remaining-=n;if(p>0)cash.safeTransferFrom(msg.sender,l.seller,p);land.safeTransferFrom(l.seller,msg.sender,l.id,n,"");emit Trade(k,msg.sender,n,p);}
 function redeem(uint256 id,uint256 n) external nonReentrant {require(!freeMode&&n>0&&msg.sender!=firm,"invalid redemption");uint256 p=land.redemptionPrice(id)*n;require(p>0,"no redemption price");cash.safeTransferFrom(firm,msg.sender,p);land.safeTransferFrom(msg.sender,firm,id,n,"");emit Redeemed(msg.sender,id,n,p);}
}
