// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import {Tochi, tochiLib} from "tochi/Tochi.sol";
import {BaseScript} from "./BaseScript.sol";
import {ProtocolFeeController} from "../src/ProtocolFeeController.sol";
import {IProtocolFees} from "../src/interfaces/IProtocolFees.sol";

using tochiLib for Tochi;

/**
 * @dev DeployCLProtocolFeeController runs two transactions:
 *   1) deploy a new ProtocolFeeController
 *   2) transfer ownership to the configured protocolFeeControllerOwner
 *
 * @notice The protocolFeeControllerOwner must call acceptOwnership on the controller after running this script.
 *         If this is your first time deploying, you should also run `SetCLProtocolFeeController`
 *         to register the new controller with your CLPoolManager.
 *
 * Usage:
 *   CONFIG=$NETWORK PRIVATE_KEY=$PRIVATE_KEY forge script \
 *     script/03_DeployCLProtocolFeeController.s.sol:DeployCLProtocolFeeController \
 *     -vvv --rpc-url $RPC_URL --broadcast --slow --verify
 */

contract DeployCLProtocolFeeController is BaseScript {
    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        address clPoolManager = tochi.getAddress("clPoolManager");
        address feeControllerOwner = tochi.getAddress("protocolFeeControllerOwner");

        console.log("Deployer address: ", deployer);
        console.log("CLPoolManager address: ", clPoolManager);
        console.log("ProtocolFeeController owner: ", feeControllerOwner);

        vm.startBroadcast(deployerPrivateKey);

        // 1/2: Deploy ProtocolFeeController
        console.log("1/2: Deploying ProtocolFeeController...");
        ProtocolFeeController controller = new ProtocolFeeController(clPoolManager);
        console.log("ProtocolFeeController deployed at:", address(controller));

        // 2/2: Transfer ownership
        console.log("2/2: Transferring ownership to protocolFeeControllerOwner...");
        controller.transferOwnership(feeControllerOwner);
        console.log("Ownership transfer initiated; new owner must accept.");

        vm.stopBroadcast();
    }
}

/**
 * @dev SetCLProtocolFeeController calls `setProtocolFeeController` on an existing CLPoolManager.
 *
 * @notice Use this when first deploying to register your new ProtocolFeeController.
 *
 * Usage:
 *   CONFIG=$NETWORK PRIVATE_KEY=$PRIVATE_KEY forge script \
 *     script/03_DeployCLProtocolFeeController.s.sol:SetCLProtocolFeeController \
 *     -vvv --rpc-url $RPC_URL --broadcast --slow
 */
contract SetCLProtocolFeeController is BaseScript {
    function run() public {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);
        address clPoolManager = tochi.getAddress("clPoolManager");
        address controllerAddr = tochi.getAddress("clProtocolFeeController");

        console.log("Deployer address:", deployer);
        console.log("CLPoolManager address:", clPoolManager);
        console.log("ProtocolFeeController address:", controllerAddr);

        vm.startBroadcast(deployerKey);

        console.log("Registering ProtocolFeeController with CLPoolManager...");
        IProtocolFees(clPoolManager).setProtocolFeeController(
            ProtocolFeeController(controllerAddr)
        );
        console.log("Protocol fee controller set successfully.");

        vm.stopBroadcast();
    }
}