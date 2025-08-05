// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import {Tochi, tochiLib} from "tochi/Tochi.sol";
import {BaseScript} from "./BaseScript.sol";
import {CLPoolManagerOwner, ICLPoolManagerWithPauseOwnable} from "../src/pool-cl/CLPoolManagerOwner.sol";

using tochiLib for Tochi;

/**
 * @dev DeployCLPoolManagerOwner runs two transactions:
 *   1) deploy a new CLPoolManagerOwner linked to an existing CLPoolManager
 *   2) transfer ownership of the CLPoolManagerOwner to the pool owner
 *
 * @notice After running this script:
 *   - the poolOwner must call `acceptOwnership()` on the deployed CLPoolManagerOwner
 *   - execute clPoolManager.transferOwnership(clPoolManagerOwner)
 *
 * Usage:
 *   CONFIG=$NETWORK PRIVATE_KEY=$PRIVATE_KEY forge script \
 *     script/04_DeployCLPoolManagerOwner.s.sol:DeployCLPoolManagerOwner \
 *     -vvv --rpc-url $RPC_URL --broadcast --slow --verify
 */
contract DeployCLPoolManagerOwner is BaseScript {
    function run() public {
        uint256 deployerKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerKey);
        address poolOwner = tochi.getAddress("poolOwner");
        address clPoolManager = tochi.getAddress("clPoolManager");

        console.log("Deployer address:", deployer);
        console.log("Pool owner address:", poolOwner);
        console.log("CLPoolManager address:", clPoolManager);

        vm.startBroadcast(deployerKey);

        // 1/2: Deploy CLPoolManagerOwner
        console.log("1/2: Deploying CLPoolManagerOwner...");
        CLPoolManagerOwner ownerContract = new CLPoolManagerOwner(
            ICLPoolManagerWithPauseOwnable(clPoolManager)
        );
        console.log("CLPoolManagerOwner deployed at:", address(ownerContract));

        // 2/2: Transfer ownership to pool owner
        console.log("2/2: Transferring ownership to pool owner...");
        ownerContract.transferOwnership(poolOwner);
        console.log("Ownership transfer initiated; pool owner must accept.");

        vm.stopBroadcast();
    }
}