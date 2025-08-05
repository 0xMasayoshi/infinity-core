// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {TochiScript} from "tochi/TochiScript.sol";

abstract contract BaseScript is TochiScript {
    function _configDir() internal pure override returns (string memory) {
        return "/script/config";
    }
    function _configName() internal view override returns (string memory) {
        return vm.envString("CONFIG");
    }
}