// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import {Tochi, tochiLib} from "tochi/Tochi.sol";
import {BaseScript} from "./BaseScript.sol";
import {Vault} from "../src/Vault.sol";

using tochiLib for Tochi;

/**
 * @dev DeployVault runs two transactions:
 *   1) deploy a new Vault contract
 *   2) transfer ownership to the pool owner
 * 
 * @notice The pool owner must call acceptOwnership on the vault after execution.
 *
 * Usage:
 *   CONFIG=$NETWORK PRIVATE_KEY=$PRIVATE_KEY forge script \
 *     script/01_DeployVault.s.sol:DeployVault \
 *     -vvv --rpc-url $RPC_URL --broadcast --slow --verify
 */
contract DeployVault is BaseScript {
    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        address poolOwner = tochi.getAddress("poolOwner");

        console.log("Deployer address:", deployer);
        console.log("Pool owner address:", poolOwner);

        vm.startBroadcast(deployerPrivateKey);

        // 1/2: Deploy Vault
        console.log("1/2: Deploying Vault...");
        Vault vault = new Vault();
        console.log("Vault deployed at:", address(vault));

        // 2/2: Transfer ownership
        console.log("2/2: Transferring ownership to pool owner...");
        vault.transferOwnership(poolOwner);
        console.log("Ownership transfer initiated; new owner must accept.");

        vm.stopBroadcast();
    }
}