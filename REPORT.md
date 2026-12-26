# BSC Intent Settlement 特权 Solver 演示报告

## 一、实验范围

本报告记录一组在 BSC 主网（chain ID 56）上进行的隔离演示，用于展示 OKX Intent Swap `Settlement` 合约在 solver 白名单授权下的实际行为。

`Settlement.sol` 使用 OKX 官方仓库中未经修改的同一份源码，对应提交为：

[`5a6f66a0d99b2556134efe57f70814342d7bf361`](https://github.com/okxlabs/Web3-DEX-EVM-IntentSwap/commit/5a6f66a0d99b2556134efe57f70814342d7bf361)

其中：

- `DemoApproveProxy`、`DemoToken`、`DemoLiquidity` 是为本次演示编写的配套合约；
- 仅使用自行发行的测试代币和自行创建的订单；
- 未使用 OKX 已部署的合约、OKX 的真实 solver、第三方授权或第三方订单；
- 实验结果用于说明合约在 solver 白名单下的权限与行为，不构成针对其他 OKX 用户的实际攻击证据。

## 二、已部署并验证的合约

以下合约均部署在 BSC 主网，并已通过 BscScan 源码验证。

| 合约 | 地址 | BscScan |
|---|---|---|
| DemoToken（DIN） | `0x21BbA2d1b5c8Ad1126FA54D2A2d235E560CB5c96` | [链接](https://bscscan.com/address/0x21BbA2d1b5c8Ad1126FA54D2A2d235E560CB5c96) |
| DemoToken（DOUT） | `0xEDC65E1D99aaea8E87Ef28A97722b6fA51AEABba` | [链接](https://bscscan.com/address/0xEDC65E1D99aaea8E87Ef28A97722b6fA51AEABba) |
| DemoApproveProxy | `0x30281Ba34F20e653CA339e3B64Dc6d656Ab8F4B0` | [链接](https://bscscan.com/address/0x30281Ba34F20e653CA339e3B64Dc6d656Ab8F4B0) |
| Settlement | `0x868f1A719DC3D19f1c5282E5a00128C1d954c448` | [链接](https://bscscan.com/address/0x868f1A719DC3D19f1c5282E5a00128C1d954c448) |
| DemoLiquidity | `0x481295C4890688d2De6B247B7f536bF866F0F30c` | [链接](https://bscscan.com/address/0x481295C4890688d2De6B247B7f536bF866F0F30c) |
| PancakeSwap V2 Pair（DIN/DOUT） | `0xc5D9360aFEfBFFf830567c9529204764b236d0E3` | [链接](https://bscscan.com/address/0xc5D9360aFEfBFFf830567c9529204764b236d0E3) |

演示账户：

- owner 与 victim：`0x25A2226514C47a828Ee358ed2d86e8A029c8FB5a`
- 加入白名单的 solver EOA：`0xD5551DA81F06DC5fCaA4634A6a9Ab04E41B73a26`

向 solver 转入 gas 的交易：

[`0x38e933cb9c3ba7557ac1013588fa3ce2f7c17c166d417df376f4734b5190f305`](https://bscscan.com/tx/0x38e933cb9c3ba7557ac1013588fa3ce2f7c17c166d417df376f4734b5190f305)

owner 调用 `addSolver` 添加白名单的交易：

[`0x5b5a0df1505ae657c72b9dfe866717b2ecb45b14c9d1bbc1359ae7af75d2dcef`](https://bscscan.com/tx/0x5b5a0df1505ae657c72b9dfe866717b2ecb45b14c9d1bbc1359ae7af75d2dcef)

## 三、订单执行结果

| 场景 | 结算交易 | Solver 获得 DIN | LP 获得 DIN | Victim 获得 DOUT |
|---|---|---:|---:|---:|
| 正常订单：`minReturn = 90`，solver fee = 1% | [`0x8972b021…9ccf`](https://bscscan.com/tx/0x8972b021dceb15150ed41f9f1809e48653dcd76c36f50faecbae4c3df5d89ccf) | 1 | 99 | 94.05 |
| 零最低回报订单：`minReturn = 0`，solver fee = 100%，不执行 swap | [`0x032bc21e…6ec3`](https://bscscan.com/tx/0x032bc21eb967fecb07b407ddbe6a10ae55100f51c0a79b1b665976fc605d6ec3) | 100 | 0 | 0 |
| 正常 LP 订单：`minReturn = 90`，solver fee = 1% | [`0x273602f7…055b`](https://bscscan.com/tx/0x273602f7ebf8ed5470f592cba80e39773d2b77c54c4d4ca63121d31b8add055b) | 1 | 99 | 94.05 |
| 真实 PancakeSwap V2 Pair 订单：`minReturn = 85`，solver fee = 1% | [`0x4f26d7ec…21d4`](https://bscscan.com/tx/0x4f26d7ecb857bd90d9a5ae23d5fc8eb0ac150a9afdfbd07798e6a509ac9121d4) | 1 | 99 | 89.876928607670972307 |

## 四、真实 Uniswap V2 LP 验证

PancakeSwap V2 使用 Uniswap V2 Pair 架构。第四笔订单使用的是真实 Pair，而非自定义的 `DemoLiquidity` 合约。

相关合约：

- Factory：`0xcA143Ce32Fe78f1f7019d7d551a6402fc5350c73`
- Router：`0x10ED43C718714eb63d5aA57B78B54704E256024E`
- Pair：`0xc5D9360aFEfBFFf830567c9529204764b236d0E3`

owner 在以下交易中添加 `1000 DIN + 1000 DOUT` 流动性：

[`0x1b5b29a2…7ed0`](https://bscscan.com/tx/0x1b5b29a2411258d8ba4fe3e9c6692d982a827464095c64848861a882b6107ed0)

由此获得真实的 LP 仓位：`999.999999999999999000` LP Token。Pair 的 `token0()` 为 DIN，`token1()` 为 DOUT。

执行真实 LP 订单时，Settlement 先将 `99 DIN` 转入 Pair，然后调用：

```text
swap(0, 89876928607670972307, Settlement, "")
```

Pair 向 Settlement 转回 `89.876928607670972307 DOUT`，随后 Settlement 将输出支付给 victim。该输出高于订单签名的 `85 DOUT` 最低回报。

兑换后 Pair 的储备为：

- DIN：`1099`
- DOUT：`910.123071392329027693`

四笔结算完成后的最终余额：

- victim 的 DIN：`0`
- solver 的 DIN：`103`
- DemoLiquidity 的 DIN：`198`
- victim 的 DOUT：`277.976928607670972307`
- Settlement 的 DIN 和 DOUT：均为 `0`

## 五、零最低回报订单说明了什么

`solverFeeInfo` 由 solver 在调用 `settle()` 时提供，不包含在用户的 EIP-712 订单签名中。在本隔离订单中：

- 用户签名的 `toTokenAmount = 0`；
- solver 设置 `feePercent = 1_000_000_000`，即 100%；
- 费用方向为 FROM Token。

因此：

```text
fromGross       = 100 DIN
solver fee      = 100 DIN
netFromForSwap  = 0 DIN
toGross         = 0 DOUT
minReturn       = 0 DOUT
```

全部签名输入金额通过正常的 `_executeFundPulls` 路径，从 victim 转给了 solver。该交易不需要 interaction，也不需要伪造代币余额。

此结果成立的前提是订单签名的最低回报明确为 `0`。它不能绕过正数 `minReturn` 检查。

两笔使用 `DemoLiquidity` 的正常订单形成对照：solver 收取 1% 费用，LP 收到剩余 99 DIN，victim 收到 94.05 DOUT，高于订单签名的 90 DOUT 最低回报。第四笔订单则使用真实 Uniswap V2 Pair，再次验证正常兑换流程。

## 六、复现方法

部署脚本和四份 EIP-712 订单数据已包含在仓库中：

- `script/LocalIntentDemo.s.sol`
- `typed_data.json`
- `typed_data_zero.json`
- `typed_data_lp.json`
- `typed_data_uniswap_lp.json`

编译官方合约及演示脚本：

```bash
forge build --skip test
```

使用已有 BNB 的 BSC 账户及加密 keystore 部署：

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

使用 victim 的密钥签名订单：

```bash
cast wallet sign --data --from-file typed_data.json \
  --keystore <VICTIM_KEYSTORE_PATH> \
  --password <KEYSTORE_PASSWORD>
```

随后向部署的 `DemoApproveProxy` 授权，使用 `cast calldata` 生成对应的 `settle()` 参数，并由 solver EOA 提交交易。上述 BscScan 链接可用于核对交易参数和回执。

## 七、源码与敏感信息处理

`keys/` 目录已在 `.gitignore` 中排除。本报告及公开仓库不包含私钥、keystore 文件、Etherscan API key、RPC 凭据或本地构建缓存。
