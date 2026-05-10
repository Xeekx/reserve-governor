// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import { ReserveOptimisticGovernorNewStakingVaultTest } from "./ReserveOptimisticGovernor.t.sol";
import { IERC20 } from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import { Test } from "forge-std/Test.sol";

contract VulnerabilitiesTest is ReserveOptimisticGovernorNewStakingVaultTest {
    function test_Cancel_Double_Transition() public {
        address[] memory targets = new address[](1);
        uint256[] memory values = new uint256[](1);
        bytes[] memory calldatas = new bytes[](1);

        targets[0] = address(underlying);
        values[0] = 0;
        calldatas[0] = abi.encodeWithSelector(IERC20.transfer.selector, address(this), 1_000e18);

        string memory description = "Cancel Double Transition Attack";

        vm.prank(optimisticProposer);
        uint256 proposalId = governor.proposeOptimistic(targets, values, calldatas, description);

        vm.warp(block.timestamp + 5);

        vm.prank(alice);
        governor.castVote(proposalId, 0);

        vm.prank(bob);
        vm.expectRevert();
        governor.castVote(proposalId, 0);
    }
}
