// SPDX-License-Identifier: MIT
pragma solidity =0.8.30;

/**
 * @title IBridge
 * @author Whitechain
 * @notice Interface for a Bridge contract enabling cross-chain token transfers
 * using a Lock/Burn and Unlock/Mint mechanism.
 */
interface IBridge {
    /**
     * @notice Struct for initializing the Bridge contract.
     * @param mapperAddress The address of the Mapper contract used for token mapping.
     * @param emergencyAddress The address of the emergency role.
     * @param multisigAddress The address of the multisig role.
     * @param relayerAddress The address of the relayer role.
     */
    struct InitParams {
        address mapperAddress;
        address emergencyAddress;
        address multisigAddress;
        address relayerAddress;
    }

    /**
     * @notice Struct for storing parameters of an ECDSA signature.
     * @param r The r-component of the ECDSA signature.
     * @param s The s-component of the ECDSA signature.
     * @param salt A random value that allows creating different signatures for the same message having
     * replay attack protection at the same time.
     * @param deadline The timestamp until which the signature remains valid.
     * @param v The recovery byte of the ECDSA signature.
     */
    struct ECDSAParams {
        bytes32 r;
        bytes32 s;
        bytes32 salt;
        uint64 deadline;
        uint8 v;
    }

    /**
     * @notice Struct for storing parameters of a token bridge request.
     * @param mapId The ID of the token mapping in the Mapper contract.
     * @param amount The amount of tokens to be bridged.
     * @param toAddress The recipient's address on the target chain.
     */
    struct BridgeParams {
        uint256 mapId;
        uint256 amount;
        bytes32 toAddress;
    }

    /**
     * @notice Struct for storing parameters of a token receiving request.
     * @param externalId An external identifier for tracking the bridge transaction.
     * @param mapId The ID of the token mapping in the Mapper contract.
     * @param amount The amount of tokens to be received.
     * @param fromAddress The sender's address on the origin chain.
     * @param toAddress The recipient's address on the target chain.
     */
    struct ReceiveTokensParams {
        bytes32 externalId;
        uint256 mapId;
        uint256 amount;
        bytes32 fromAddress;
        bytes32 toAddress;
    }

    /**
     * @notice Struct for combining bridge parameters with an ECDSA signature.
     * @param bridgeParams The struct containing token bridge details.
     * @param ECDSAParams The struct containing ECDSA signature details.
     */
    struct BridgeTokensParams {
        BridgeParams bridgeParams;
        ECDSAParams ECDSAParams;
    }

    /**
     * @notice Struct for combining withdraw parameters with transfer method selection.
     * @param tokenAddress The token address (bytes32) to withdraw liquidity for.
     * @param recipientAddress The address that will receive the withdrawn tokens.
     * @param amount The amount of tokens to withdraw.
     * @param useTransfer Flag that determines which transfer method to use.
     * If true, the contract will use a direct `transfer` call.
     * If false, it will use a low-level call with safety checks `safeTransfer` or `safeTransferFore`.
     */
    struct WithdrawTokenLiquidityParams {
        bytes32 tokenAddress;
        address recipientAddress;
        uint256 amount;
        bool useTransfer;
    }

    /**
     * @notice Struct for combining withdraw parameters with transfer method selection.
     * @param recipientAddress The address that will receive the withdrawn coins.
     * @param amount The amount of coin to withdraw.
     */
    struct WithdrawCoinLiquidityParams {
        address recipientAddress;
        uint256 amount;
    }

    /**
     * @notice Struct to track daily volumes for a token/relayer combination.
     * Reuses the same storage slot by overwriting previous day's data when a new day starts.
     * @param dayStartTimestamp The timestamp when the 24-hour window started. 0 if not initialized.
     * @param dayVolume Volume for the current day. Reset to 0 when 24 hours have passed.
     */
    struct DailyVolumeTracker {
        uint256 dayStartTimestamp;
        uint256 dayVolume;
    }

    /**
     * @notice Emitted when tokens are deposited into the bridge.
     * Triggered in the `bridgeTokens` function upon a successful deposit.
     * @param fromAddress The sender's address on the origin chain.
     * @param toAddress The recipient's address on the target chain.
     * @param originTokenAddress The address of the token on the origin chain.
     * @param targetTokenAddress The address of the token on the target chain.
     * @param amount The amount of tokens deposited.
     * @param originChainId The ID of the origin chain.
     * @param targetChainId The ID of the target chain.
     */
    event Deposit(
        bytes32 indexed fromAddress,
        bytes32 indexed toAddress,
        bytes32 indexed originTokenAddress,
        bytes32 targetTokenAddress,
        uint256 amount,
        uint256 originChainId,
        uint256 targetChainId
    );

    /**
     * @notice Emitted when tokens are withdrawn from the bridge.
     * Triggered in the `receiveTokens` function upon a successful withdrawal.
     * @param fromAddress The sender's address on the target chain.
     * @param toAddress The recipient's address on the origin chain.
     * @param targetTokenAddress The address of the token on the target chain.
     * @param originTokenAddress The address of the token on the origin chain.
     * @param externalId An external identifier for tracking the bridge transaction.
     * @param amount The amount of tokens withdrawn.
     * @param originChainId The ID of the origin chain.
     * @param targetChainId The ID of the target chain.
     */
    event Withdrawal(
        bytes32 indexed fromAddress,
        bytes32 indexed toAddress,
        bytes32 indexed targetTokenAddress,
        bytes32 originTokenAddress,
        bytes32 externalId,
        uint256 amount,
        uint256 originChainId,
        uint256 targetChainId
    );

    /**
     * @notice Emitted when the Mapper contract address is updated.
     * Triggered in the `changeMapperAddress` function.
     * @param account The address of the account that initiated the change.
     * @param oldAddress The previous address of the Mapper contract.
     * @param newAddress The new address of the Mapper contract.
     */
    event MapperAddressChanged(address indexed account, address indexed oldAddress, address indexed newAddress);

    /**
     * @notice Emitted when the EMERGENCY address withdraws accumulated gas funds.
     * @param account The address that received the funds.
     * @param amount The amount of gas funds withdrawn.
     */
    event GasAccumulatedWithdrawn(address indexed account, uint256 indexed amount);

    /**
     * @notice Emitted when the MULTISIG address withdraws liquidity from the contract.
     * @param account The address that received the funds.
     * @param token The token address.
     * @param amount The amount of funds withdrawn.
     * @param useTransfer Flag that determines which transfer method to use.
     * If true, the contract will use a direct `transfer` call.
     * If false, it will use a low-level call with safety checks `safeTransfer` or `safeTransferFore`.
     */
    event LiquidityTokenWithdrawn(
        address indexed account,
        address indexed token,
        uint256 indexed amount,
        bool useTransfer
    );

    /**
     * @notice Emitted when the EMERGENCY address withdraws liquidity from the contract.
     * @param account The address that received the funds.
     * @param amount The amount of funds withdrawn.
     */
    event LiquidityCoinWithdrawn(address indexed account, uint256 indexed amount);

    /**
     * @notice Emitted when tokens are deposited into the contract.
     * @param account The address that sent the tokens.
     * @param token The token address.
     * @param amount The amount of tokens deposited.
     */
    event TokensDeposited(address indexed account, address indexed token, uint256 indexed amount);

    /**
     * @notice Emitted when native coins are deposited into the contract.
     * @param account The address that sent the coins.
     * @param amount The amount of coins deposited.
     */
    event CoinsDeposited(address indexed account, uint256 indexed amount);

    /**
     * @notice Emitted when a daily limit is set or updated.
     * @param token The token address (bytes32). bytes32(0) for native coin.
     * @param relayer The relayer address.
     * @param newLimit The new daily limit.
     * @param oldLimit The previous daily limit.
     */
    event DailyLimitSet(bytes32 indexed token, address indexed relayer, uint256 indexed newLimit, uint256 oldLimit);

    /**
     * @notice Emitted when the deposit side of the bridge is paused or resumed.
     * @param account The address that made the change.
     * @param paused True if deposits are now blocked.
     */
    event DepositsPausedSet(address indexed account, bool indexed paused);

    /**
     * @notice Emitted when the withdrawal side of the bridge is paused or resumed.
     * @param account The address that made the change.
     * @param paused True if withdrawals are now blocked.
     */
    event WithdrawalsPausedSet(address indexed account, bool indexed paused);

    /**
     * @notice Emitted when the MULTISIG address sets the gas forwarded with native coin payouts in `receiveTokens`.
     * @param account The address that set the gas limit.
     * @param newGasLimit The new gas limit.
     * @param oldGasLimit The previous gas limit.
     */
    event GasLimitSet(address indexed account, uint256 indexed newGasLimit, uint256 indexed oldGasLimit);

    /**
     * @notice Deposits tokens into the bridge contract.
     * This function locks or burns tokens depending on the bridging mechanism.
     * @param bridgeTokensParams The struct containing parameters for the bridging process.
     */
    function bridgeTokens(BridgeTokensParams calldata bridgeTokensParams) external payable;

    /**
     * @notice Receives tokens from the bridge contract.
     * This function unlocks or mints tokens depending on the withdrawal mechanism.
     * Each `externalId` can be used only once, a repeated call with the same `externalId` reverts.
     * Only the address with RELAYER role can call this function.
     * @param receiveTokensParams The struct containing parameters for the receiving process.
     */
    function receiveTokens(ReceiveTokensParams calldata receiveTokensParams) external;

    /**
     * @notice Withdraws accumulated gas compensation funds to the EMERGENCY address.
     * Transfers the entire gasAccumulated balance to the EMERGENCY address and resets the counter.
     * Only the address with EMERGENCY role can call this function.
     * Emits a {GasAccumulatedWithdrawn} event on success.
     */
    function withdrawGasAccumulated() external;

    /**
     * @notice Withdraws token liquidity from the contract to the withdrawRecipient.
     * Transfers the balance held by the contract to the withdrawRecipient.
     * Only the address with MULTISIG role can call this function.
     * @param withdrawTokenLiquidityParams The struct containing parameters for the withdraw process.
     */
    function withdrawTokenLiquidity(WithdrawTokenLiquidityParams calldata withdrawTokenLiquidityParams) external;

    /**
     * @notice Withdraws coin liquidity from the contract to the withdrawRecipient.
     * Transfers the balance held by the contract to the withdrawRecipient.
     * Only the address with EMERGENCY role can call this function.
     * @param withdrawCoinLiquidityParams The struct containing parameters for the withdraw process.
     */
    function withdrawCoinLiquidity(WithdrawCoinLiquidityParams calldata withdrawCoinLiquidityParams) external;

    /**
     * @notice Sets or updates the daily limit for a specific token and relayer.
     * Only the address with MULTISIG role can call this function.
     * @param tokenAddress The token address (bytes32). Use bytes32(0) for native coin.
     * @param relayer The relayer address.
     * @param limit The daily limit amount.
     */
    function setDailyLimit(bytes32 tokenAddress, address relayer, uint256 limit) external;

    /**
     * @notice Pauses or resumes the deposit side of the bridge.
     * While paused, `bridgeTokens` reverts. Withdrawals are unaffected, so a deposit already
     * emitted on the counterpart chain can still be paid out.
     * Only the address with PAUSER role can call this function.
     * Emits a {DepositsPausedSet} event on success.
     * @param paused True to block deposits, false to allow them.
     */
    function setDepositsPaused(bool paused) external;

    /**
     * @notice Pauses or resumes the withdrawal side of the bridge.
     * While paused, `receiveTokens` reverts.
     * Only the address with PAUSER role can call this function.
     * Emits a {WithdrawalsPausedSet} event on success.
     * @param paused True to block withdrawals, false to allow them.
     */
    function setWithdrawalsPaused(bool paused) external;

    /**
     * @notice Sets the gas forwarded with the native coin payout to the recipient in `receiveTokens`.
     * Coin payouts revert until it is set. `withdrawGasAccumulated` and `withdrawCoinLiquidity` are not capped.
     * Only the address with MULTISIG role can call this function.
     * Emits a {GasLimitSet} event on success.
     * @param newGasLimit The new gas limit, must be greater than zero.
     */
    function setGasLimit(uint256 newGasLimit) external;
}
