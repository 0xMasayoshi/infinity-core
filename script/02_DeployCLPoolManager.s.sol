// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "forge-std/Script.sol";
import {Tochi, tochiLib} from "tochi/Tochi.sol";
import {BaseScript} from "./BaseScript.sol";
import {IVault} from "../src/interfaces/IVault.sol";
import {CLPoolManager} from "../src/pool-cl/CLPoolManager.sol";

using tochiLib for Tochi;

/**
 * @dev DeployCLPoolManager runs two transactions:
 *   1) deploy a new CLPoolManager contract
 *   2) register that manager with the Vault
 *
 * @notice After running, the Vault will have the new CLPoolManager registered as an app.
 *
 * Usage:
 *   CONFIG=$NETWORK PRIVATE_KEY=$PRIVATE_KEY forge script \
 *     script/02_DeployCLPoolManager.s.sol:DeployCLPoolManager \
 *     -vvv -rpc-url $RPC_URL --broadcast --slow --verify
 */
contract DeployCLPoolManager is BaseScript {
    function run() public {
        uint256 deployerPrivateKey = vm.envUint("PRIVATE_KEY");
        address deployer = vm.addr(deployerPrivateKey);
        address vaultAddress = tochi.getAddress("vault");

        console.log("Deployer address:", deployer);
        console.log("Vault address:", vaultAddress);

        vm.startBroadcast(deployerPrivateKey);

        // 1/2: Deploy CLPoolManager
        console.log("1/2: Deploying CLPoolManager...");
        CLPoolManager manager = new CLPoolManager(IVault(vaultAddress));
        console.log("CLPoolManager deployed at:", address(manager));

        // 2/2: Register CLPoolManager with Vault
        console.log("2/2: Registering CLPoolManager with Vault...");
        IVault(vaultAddress).registerApp(address(manager));
        console.log("Registration complete");

        vm.stopBroadcast();
    }
}
