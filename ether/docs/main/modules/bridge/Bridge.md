

## Bridge

Contract for cross-chain token and coin transfers.

**Inherits:** [Initializable](../../../../@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.md) [UUPSUpgradeable](../../../../@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.md) [AccessControlUpgradeable](../../../../@openzeppelin/contracts-upgradeable/access/AccessControlUpgradeable.md) [ReentrancyGuardUpgradeable](../../../../@openzeppelin/contracts-upgradeable/security/ReentrancyGuardUpgradeable.md) [IBridge](interfaces/IBridge.md)
## Modifiers
#### nonZeroAddress

```solidity
modifier nonZeroAddress(address addr)
```

Modifier to validate that an address is not the zero address.

| Name | Type | Description |
| ---- | ---- | ----------- |
| addr | address | Address to be checked. |

#### nonZeroBytes32

```solidity
modifier nonZeroBytes32(bytes32 _bytes)
```

Modifier to validate that a bytes32 identifier is not zero.

| Name | Type | Description |
| ---- | ---- | ----------- |
| _bytes | bytes32 | The bytes32 value to be checked. |

#### nonZeroUint256

```solidity
modifier nonZeroUint256(uint256 num)
```

Modifier to ensure a provided number is greater than zero.

| Name | Type | Description |
| ---- | ---- | ----------- |
| num | uint256 | The number to check. |

#### whenDepositsNotPaused

```solidity
modifier whenDepositsNotPaused()
```

Modifier blocking a function while the deposit side is frozen.

#### whenWithdrawalsNotPaused

```solidity
modifier whenWithdrawalsNotPaused()
```

Modifier blocking a function while the withdrawal side is frozen.

## Public variables
#### EMERGENCY_ROLE
```solidity
bytes32 constant EMERGENCY_ROLE = 0xbf233dd2aafeb4d50879c4aa5c81e96d92f6e6945c906a58f9f2d1c1631b4b26
```
**Selector**: `0x20df4359`

Role for the emergency address.
This role is responsible for withdrawing gas accumulated.

#### MULTISIG_ROLE
```solidity
bytes32 constant MULTISIG_ROLE = 0xa5a0b70b385ff7611cd3840916bd08b10829e5bf9e6637cf79dd9a427fc0e2ab
```
**Selector**: `0xe328400c`

Role for the multisig address.
This role is responsible for changing the address of the Mapper contract.

#### RELAYER_ROLE
```solidity
bytes32 constant RELAYER_ROLE = 0xe2b7fb3b832174769106daebcfd6d1970523240dda11281102db9363b83b0dc4
```
**Selector**: `0x926d7d7f`

Role for the relayer address.
This role is responsible for receiving tokens from the origin chain.

#### PAUSER_ROLE
```solidity
bytes32 constant PAUSER_ROLE = 0x65d7a28e3265b37a6474929f336521b332c1681b933f6cb9f3376673440d862a
```
**Selector**: `0xe63ab1e9`

Role for the pauser address.
This role is responsible only for freezing and unfreezing the deposit and withdrawal sides of the bridge.

#### gasAccumulated
```solidity
uint256 gasAccumulated
```
**Selector**: `0x4c5f4156`

Accumulated gas fees paid by users during bridging.
Tracks the total amount of coins collected for gas compensation,
which can later be withdrawn by the address with EMERGENCY role and is reset after each withdrawal.

#### Mapper
```solidity
contract IMapper Mapper
```
**Selector**: `0x2002164a`

Contract responsible for mapping tokens across chains.
Used to check if a token is allowed for deposit or withdrawal.

#### usedHashes
```solidity
mapping(bytes32 &#x3D;&gt; bool) usedHashes
```
**Selector**: `0xaef18bf7`

Tracks which message hashes have already been used to prevent replay attacks.
The hash should be computed from all critical parameters and marked as used after successful execution.

#### dailyLimits
```solidity
mapping(bytes32 &#x3D;&gt; mapping(address &#x3D;&gt; uint256)) dailyLimits
```
**Selector**: `0x914d6a6c`

Daily limit per token and per relayer.
Use bytes32(0) for native coin.
Mapping: tokenAddress (bytes32) &#x3D;&gt; relayerAddress &#x3D;&gt; dailyLimit

#### dailyVolumes
```solidity
mapping(bytes32 &#x3D;&gt; mapping(address &#x3D;&gt; struct IBridge.DailyVolumeTracker)) dailyVolumes
```
**Selector**: `0x8e1b6248`

Tracks received volume per token, per relayer.
Reuses the same storage slot by overwriting previous day&#x27;s data when a new day starts.
Mapping: tokenAddress &#x3D;&gt; relayerAddress &#x3D;&gt; DailyVolumeTracker

#### usedExternalIds
```solidity
mapping(bytes32 &#x3D;&gt; bool) usedExternalIds
```
**Selector**: `0x8329014a`

Tracks which external identifiers have already been paid out to prevent replay attacks.

#### depositsPaused
```solidity
bool depositsPaused
```
**Selector**: `0x60da3e83`

True while the deposit side is frozen. Set by the PAUSER role.

#### withdrawalsPaused
```solidity
bool withdrawalsPaused
```
**Selector**: `0xe9f2838e`

True while the withdrawal side is frozen. Set by the PAUSER role.

#### gasLimit
```solidity
uint256 gasLimit
```
**Selector**: `0xf68016b7`

Gas forwarded with the native coin payout to the recipient in &#x60;receiveTokens&#x60;.
Caps what a recipient contract can spend in its &#x60;receive&#x60; or &#x60;fallback&#x60;, so a recipient cannot
consume the whole relayer transaction gas or return an oversized payload. Set by the MULTISIG role,
coin payouts revert until it is set.

## Functions
#### constructor

```solidity
constructor() public
```

#### receive

```solidity
receive() external payable
```

Allows the contract to receive coins.
Triggered when coins is sent directly to the contract without any calldata.
Emits a {CoinsDeposited} event for tracking the deposit.

#### initialize

```solidity
function initialize(struct IBridge.InitParams initParams) external
```
**Selector**: `0x0415cc15`

Initializes the contract with the given parameters.
This function can only be called once due to the &#x60;initializer&#x60; modifier.

| Name | Type | Description |
| ---- | ---- | ----------- |
| initParams | struct IBridge.InitParams | See {IBridge-InitParams}. |

#### bridgeTokens

```solidity
function bridgeTokens(struct IBridge.BridgeTokensParams bridgeTokensParams) external payable
```
**Selector**: `0xdc5eb87c`

See {IBridge-bridgeTokens}.

| Name | Type | Description |
| ---- | ---- | ----------- |
| bridgeTokensParams | struct IBridge.BridgeTokensParams | See {IBridge-BridgeTokensParams}. |

#### receiveTokens

```solidity
function receiveTokens(struct IBridge.ReceiveTokensParams receiveTokensParams) external
```
**Selector**: `0x3718ebba`

See {IBridge-receiveTokens}.

| Name | Type | Description |
| ---- | ---- | ----------- |
| receiveTokensParams | struct IBridge.ReceiveTokensParams | See {IBridge-ReceiveTokensParams}. |

#### withdrawGasAccumulated

```solidity
function withdrawGasAccumulated() external
```
**Selector**: `0xc987658a`

See {IBridge-withdrawGasAccumulated}.

#### withdrawTokenLiquidity

```solidity
function withdrawTokenLiquidity(struct IBridge.WithdrawTokenLiquidityParams withdrawTokenLiquidityParams) external
```
**Selector**: `0x24bde2c2`

See {IBridge-withdrawTokenLiquidity}.

| Name | Type | Description |
| ---- | ---- | ----------- |
| withdrawTokenLiquidityParams | struct IBridge.WithdrawTokenLiquidityParams | See {IBridge-WithdrawTokenLiquidityParams}. |

#### withdrawCoinLiquidity

```solidity
function withdrawCoinLiquidity(struct IBridge.WithdrawCoinLiquidityParams withdrawCoinLiquidityParams) external
```
**Selector**: `0x64ad4eec`

See {IBridge-withdrawCoinLiquidity}.

| Name | Type | Description |
| ---- | ---- | ----------- |
| withdrawCoinLiquidityParams | struct IBridge.WithdrawCoinLiquidityParams | See {IBridge-WithdrawCoinLiquidityParams}. |

#### depositTokens

```solidity
function depositTokens(uint256 mapId, uint256 amount) external
```
**Selector**: `0xf16ad51e`

Allows users to deposit tokens into the contract.
Requires prior approval from the user.
Only the address with EMERGENCY role can call this function.
Emits a {TokensDeposited} event.

| Name | Type | Description |
| ---- | ---- | ----------- |
| mapId | uint256 | The ID of the token mapping in the Mapper contract. |
| amount | uint256 | Amount of tokens to deposit. |

#### depositCoins

```solidity
function depositCoins() external payable
```
**Selector**: `0xc57895f3`

Allows users to deposit coins into the contract.
Only the address with EMERGENCY role can call this function.
Emits a {CoinsDeposited} event.

#### changeMapperAddress

```solidity
function changeMapperAddress(address _newMapperAddress) external
```
**Selector**: `0x28ae4a97`

Changes the address of the Mapper contract.
Only the address with MULTISIG role can call this function.
Emits a {MapperAddressChanged} event on success.

| Name | Type | Description |
| ---- | ---- | ----------- |
| _newMapperAddress | address | The new address of the Mapper contract. |

#### setDailyLimit

```solidity
function setDailyLimit(bytes32 token, address relayer, uint256 limit) external
```
**Selector**: `0x75b7ba62`

Sets or updates the daily limit for a specific token and relayer.
Only the address with MULTISIG role can call this function.
Emits a {DailyLimitSet} event on success.

| Name | Type | Description |
| ---- | ---- | ----------- |
| token | bytes32 | The token address (bytes32). Use bytes32(0) for native coin. |
| relayer | address | The relayer address. |
| limit | uint256 | The daily limit amount. |

#### setDepositsPaused

```solidity
function setDepositsPaused(bool paused) external
```
**Selector**: `0x1c481e2d`

See {IBridge-setDepositsPaused}.

| Name | Type | Description |
| ---- | ---- | ----------- |
| paused | bool | True to block deposits, false to allow them. |

#### setWithdrawalsPaused

```solidity
function setWithdrawalsPaused(bool paused) external
```
**Selector**: `0xb6737162`

See {IBridge-setWithdrawalsPaused}.

| Name | Type | Description |
| ---- | ---- | ----------- |
| paused | bool | True to block withdrawals, false to allow them. |

#### setGasLimit

```solidity
function setGasLimit(uint256 newGasLimit) external
```
**Selector**: `0xee7d72b4`

See {IBridge-setGasLimit}.

| Name | Type | Description |
| ---- | ---- | ----------- |
| newGasLimit | uint256 | The gas forwarded with the native coin payout in `receiveTokens`. |

