// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {FailLensHub} from "../src/FailLensHub.sol";
import {vm} from "./Vm.sol";

/// HUB=0x… ERROR_KEY=pallet.Error FIX="…" forge script script/SubmitFix.s.sol --rpc-url $RPC --private-key $KEY --broadcast
/// If it fails: pdk debug --broadcast broadcast/
contract SubmitFix {
    function run() external returns (uint256 id) {
        FailLensHub hub = FailLensHub(vm.envAddress("HUB"));
        vm.startBroadcast();
        id = hub.submitFix(vm.envString("ERROR_KEY"), vm.envString("FIX"));
        vm.stopBroadcast();
    }
}
