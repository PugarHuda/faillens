// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.28;

// ponytail: the three cheatcodes the scripts use, instead of vendoring forge-std.
interface Vm {
    function startBroadcast() external;
    function stopBroadcast() external;
    function envString(string calldata) external view returns (string memory);
    function envAddress(string calldata) external view returns (address);
}

Vm constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));
