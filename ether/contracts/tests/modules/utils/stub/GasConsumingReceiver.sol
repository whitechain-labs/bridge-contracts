// SPDX-License-Identifier: MIT
pragma solidity =0.8.30;

/**
 * @title GasConsumingReceiver
 * @author Whitechain
 * @notice Testing utility that burns a fixed amount of gas whenever it receives coins.
 * Used to check that the Bridge caps the gas forwarded with native coin transfers.
 * It should not be used in production.
 */
contract GasConsumingReceiver {
    /**
     * @notice Amount of gas burned in `receive`.
     */
    uint256 public immutable GAS_TO_BURN;

    /**
     * @notice Initializes the receiver with the amount of gas to burn on every receipt.
     * @param _gasToBurn Amount of gas to burn in `receive`.
     */
    constructor(uint256 _gasToBurn) {
        GAS_TO_BURN = _gasToBurn;
    }

    /**
     * @notice Burns `GAS_TO_BURN` gas, running out of gas if the sender forwarded less.
     */
    receive() external payable {
        _burnGas();
    }

    /**
     * @notice Loops until `GAS_TO_BURN` gas has been spent since the call started.
     */
    function _burnGas() private view {
        uint256 start = gasleft();
        while (start - gasleft() < GAS_TO_BURN) {}
    }
}
