// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import {Tochi, tochiLib} from "tochi/Tochi.sol";
import {BaseScript} from "./BaseScript.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

using tochiLib for Tochi;

/**
 * @dev TransferPoolManagerOwner runs one transaction:
 *   1) transfer ownership of CLPoolManager to the configured poolOwner
 *
 * @notice After running this script, poolOwner becomes the owner of CLPoolManager.
 *         Ensure that CLPoolManager ownership has been transferred to CLPoolManagerOwner before running.
 *
 * Usage:
 *   CONFIG=$NETWORK PRIVATE_KEY=$PRIVATE_KEY forge script \
 *     script/05_TransferPoolManagerOwner.s.sol:TransferPoolManagerOwner \
 *     -vvv --rpc-url $RPC_URL --broadcast --slow
 */
contract TransferCLPoolManagerOwner is BaseScript {
    function run() public {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);
        address clPoolManager = tochi.getAddress("clPoolManager");
        address poolOwner = tochi.getAddress("poolOwner");

        console.log("Deployer address:", deployer);
        console.log("CLPoolManager address:", clPoolManager);
        console.log("Pool owner address:", poolOwner);

        vm.startBroadcast(deployerKey);

        console.log("Transferring ownership of CLPoolManager to poolOwner...");
        Ownable(clPoolManager).transferOwnership(poolOwner);
        console.log("Ownership transfer complete.");

        vm.stopBroadcast();
    }
}