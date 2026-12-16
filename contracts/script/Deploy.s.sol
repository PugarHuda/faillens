// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

import {FailLensHub} from "../src/FailLensHub.sol";
import {vm} from "./Vm.sol";

/// forge script script/Deploy.s.sol --rpc-url $RPC --private-key $KEY --broadcast
/// Preflight first: pdk simulate --deploy out/FailLensHub.sol/FailLensHub.json --from <deployer>
contract Deploy {
    function run() external returns (FailLensHub hub) {
        vm.startBroadcast();
        hub = new FailLensHub();
        vm.stopBroadcast();
    }
}
