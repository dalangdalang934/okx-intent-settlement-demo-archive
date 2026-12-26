# BSC Intent Settlement Privileged Solver Demo

## Scope

This is an isolated demonstration of the OKX Intent Swap `Settlement` contract under a solver allowlist. The `Settlement.sol` source is the unmodified official source at commit [`5a6f66a0d99b2556134efe57f70814342d7bf361`](https://github.com/okxlabs/Web3-DEX-EVM-IntentSwap/commit/5a6f66a0d99b2556134efe57f70814342d7bf361).

`DemoApproveProxy`, `DemoToken`, and `DemoLiquidity` are supporting contracts written for this demonstration. Only self-issued test tokens and newly created orders are used. This experiment does not use OKX deployed contracts, OKX solvers, third-party allowances, or third-party orders. The results demonstrate contract capabilities under a solver allowlist and are not evidence of an exploit against unrelated OKX users.

## Deployed and verified contracts

All contracts below are deployed on BSC mainnet (chain ID 56) and have verified source on BscScan.

| Contract | Address | BscScan |
|---|---|---|
| DemoToken (DIN) | `0x21BbA2d1b5c8Ad1126FA54D2A2d235E560CB5c96` | [link](https://bscscan.com/address/0x21BbA2d1b5c8Ad1126FA54D2A2d235E560CB5c96) |
| DemoToken (DOUT) | `0xEDC65E1D99aaea8E87Ef28A97722b6fA51AEABba` | [link](https://bscscan.com/address/0xEDC65E1D99aaea8E87Ef28A97722b6fA51AEABba) |
| DemoApproveProxy | `0x30281Ba34F20e653CA339e3B64Dc6d656Ab8F4B0` | [link](https://bscscan.com/address/0x30281Ba34F20e653CA339e3B64Dc6d656Ab8F4B0) |
| Settlement | `0x868f1A719DC3D19f1c5282E5a00128C1d954c448` | [link](https://bscscan.com/address/0x868f1A719DC3D19f1c5282E5a00128C1d954c448) |
| DemoLiquidity | `0x481295C4890688d2De6B247B7f536bF866F0F30c` | [link](https://bscscan.com/address/0x481295C4890688d2De6B247B7f536bF866F0F30c) |

Accounts:

- Owner and victim: `0x25A2226514C47a828Ee358ed2d86e8A029c8FB5a`
- Whitelisted solver EOA: `0xD5551DA81F06DC5fCaA4634A6a9Ab04E41B73a26`

The solver gas transfer was [`0x38e933cb9c3ba7557ac1013588fa3ce2f7c17c166d417df376f4734b5190f305`](https://bscscan.com/tx/0x38e933cb9c3ba7557ac1013588fa3ce2f7c17c166d417df376f4734b5190f305). The owner added the solver in [`0x5b5a0df1505ae657c72b9dfe866717b2ecb45b14c9d1bbc1359ae7af75d2dcef`](https://bscscan.com/tx/0x5b5a0df1505ae657c72b9dfe866717b2ecb45b14c9d1bbc1359ae7af75d2dcef).

## Execution results

| Scenario | Settlement transaction | Solver DIN gain | LP DIN gain | Victim DOUT gain |
|---|---|---:|---:|---:|
| Normal order: `minReturn = 90`, solver fee = 1% | [`0x8972b021…9ccf`](https://bscscan.com/tx/0x8972b021dceb15150ed41f9f1809e48653dcd76c36f50faecbae4c3df5d89ccf) | 1 | 99 | 94.05 |
| Zero-minimum order: `minReturn = 0`, solver fee = 100%, no swap | [`0x032bc21e…6ec3`](https://bscscan.com/tx/0x032bc21eb967fecb07b407ddbe6a10ae55100f51c0a79b1b665976fc605d6ec3) | 100 | 0 | 0 |
| Normal LP order: `minReturn = 90`, solver fee = 1% | [`0x273602f7…055b`](https://bscscan.com/tx/0x273602f7ebf8ed5470f592cba80e39773d2b77c54c4d4ca63121d31b8add055b) | 1 | 99 | 94.05 |

Cumulative final balances after all three settlements:

- Victim DIN balance: `0`
- Solver DIN balance: `102`
- DemoLiquidity DIN balance: `198`
- Victim DOUT balance: `188.1`
- Settlement DIN and DOUT balances: `0`

## What the zero-minimum order demonstrates

`solverFeeInfo` is supplied by the solver in `settle()` calldata and is not included in the user's EIP-712 order signature. In this isolated order, the signed `toTokenAmount` was zero and the solver supplied `feePercent = 1_000_000_000` with a FROM-token fee direction.

This produced:

```text
fromGross       = 100 DIN
solver fee      = 100 DIN
netFromForSwap  = 0 DIN
toGross         = 0 DOUT
minReturn       = 0 DOUT
```

The entire signed input amount was transferred from the victim to the solver through the normal `_executeFundPulls` path. No interaction or fabricated token balance was needed. This works because the signed minimum output was explicitly zero; it does not bypass a positive `minReturn` check.

The two normal orders show the contrasting behavior: a 1% solver fee was collected, LP received the remaining 99 DIN, and the victim received 94.05 DOUT, above the signed 90 DOUT minimum.

## Reproduction

The deployment script and all three EIP-712 order payloads are included:

- `script/LocalIntentDemo.s.sol`
- `typed_data.json`
- `typed_data_zero.json`
- `typed_data_lp.json`

Build the official contract and demo script:

```bash
forge build --skip test
```

Deploy using a funded BSC account and an encrypted keystore:

```bash
DEPLOYER_ADDRESS=<OWNER_AND_VICTIM> \
SOLVER_ADDRESS=<SOLVER_EOA> \
forge script script/LocalIntentDemo.s.sol \
  --tc LocalIntentDemo \
  --rpc-url <BSC_RPC_URL> \
  --keystore <ENCRYPTED_KEYSTORE_PATH> \
  --password <KEYSTORE_PASSWORD> \
  --broadcast
```

Sign an order with the victim's key:

```bash
cast wallet sign --data --from-file typed_data.json \
  --keystore <VICTIM_KEYSTORE_PATH> \
  --password <KEYSTORE_PASSWORD>
```

Approve the deployed `DemoApproveProxy`, ABI-encode the corresponding `settle()` arguments, and submit them from the solver EOA. The public transaction payloads and receipts can be checked at the BscScan links above.

## Source and secret handling

The `keys/` directory is excluded by `.gitignore`. No private keys, keystore files, Etherscan API keys, RPC credentials, or local build caches are included in this report.
