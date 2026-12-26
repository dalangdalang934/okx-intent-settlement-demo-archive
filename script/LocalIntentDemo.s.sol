// SPDX-License-Identifier: UNLICENSED
pragma solidity 0.8.24;

import "forge-std/Script.sol";
import {ERC20 as OZERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "../src/Settlement.sol";
import "../src/interfaces/IERC20.sol";

contract DemoToken is OZERC20 {
    constructor(string memory name_, string memory symbol_) OZERC20(name_, symbol_) {}

    function mint(address to, uint256 amount) external {
        _mint(to, amount);
    }
}

contract DemoApproveProxy {
    address public immutable owner;
    mapping(address => bool) public isAllowedProxy;

    constructor() {
        owner = msg.sender;
    }

    function addProxy(address proxy) external {
        require(msg.sender == owner, "not owner");
        isAllowedProxy[proxy] = true;
    }

    function claimTokens(address token, address who, address dest, uint256 amount) external {
        require(isAllowedProxy[msg.sender], "not allowed");
        require(IERC20(token).transferFrom(who, dest, amount), "transferFrom failed");
    }
}

contract DemoLiquidity {
    function fill(address token, uint256 amount, address recipient) external {
        require(IERC20(token).transfer(recipient, amount), "output transfer failed");
    }
}

contract LocalIntentDemo is Script {
    function run() external {
        address deployer = vm.envAddress("DEPLOYER_ADDRESS");
        address solver = vm.envAddress("SOLVER_ADDRESS");

        vm.startBroadcast();
        DemoToken inputToken = new DemoToken("Demo Input", "DIN");
        DemoToken outputToken = new DemoToken("Demo Output", "DOUT");
        DemoApproveProxy approveProxy = new DemoApproveProxy();
        Settlement settlement = new Settlement(address(approveProxy));
        DemoLiquidity liquidity = new DemoLiquidity();
        inputToken.mint(deployer, 100 ether);
        outputToken.mint(address(liquidity), 1_000 ether);
        approveProxy.addProxy(address(settlement));
        settlement.addSolver(solver);
        vm.stopBroadcast();

        console2.log("Owner and victim:", deployer);
        console2.log("Solver EOA:", solver);
        console2.log("InputToken:", address(inputToken));
        console2.log("OutputToken:", address(outputToken));
        console2.log("ApproveProxy:", address(approveProxy));
        console2.log("Settlement:", address(settlement));
        console2.log("Liquidity:", address(liquidity));
        console2.log("Settlement allowed by ApproveProxy:", approveProxy.isAllowedProxy(address(settlement)));
        console2.log("New EOA allowed as solver:", settlement.isSolver(solver));
    }
}
