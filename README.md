# FailLens

**Community fixes for Portaldot errors.** A pdk product: [pdk](https://github.com/PugarHuda/portaldot-dev-kit)
decodes a failed transaction into a fix; when it can't, FailLens is where the community answers.

- **Help Board**: post a stuck Portaldot tx with a POT bounty, helpers answer, the poster awards one
  (refund after 14 days).
- **Fix KB**: submit a fix for an error key, upvote once per address, tip the author directly.
  pdk maintainers pull the top fixes into pdk's curated KB with `pdk kb --hub`.

App: **https://faillens.vercel.app** · Contract: `contracts/src/FailLensHub.sol` · UI: `web/index.html`
(static, no build step).

## How it fits with pdk

```text
pdk debug <0x…> --evm     # decodes the revert; no fix in the KB? prints a FailLens link, pre-filled
pdk kb --hub              # reads top fixes from the FailLens contract as YAML ready for a KB PR
pdk mcp                   # AI agents get the same: explain_error, debug_evm_tx, hub_fixes
```

## Develop

```bash
cd contracts
forge test                                   # 7 tests
forge create src/FailLensHub.sol:FailLensHub --broadcast \
  --rpc-url https://test-evm-rpc-v3.portaldot.dev --private-key $KEY
```

Scripts (`contracts/script/`): `Deploy.s.sol`, and `SubmitFix.s.sol` (`HUB=… ERROR_KEY=… FIX=…`).
On Portaldot V3 **always pass `--skip-simulation`** to `forge script`. Without it, forge sizes the gas
limit from its local EVM run (391,285), revive needs ~1.7e15, and the pool answers `1010`.
Verified on the testnet. `pdk debug --broadcast broadcast/` explains any failed run, and
`pdk simulate --deploy out/FailLensHub.sol/FailLensHub.json --from <you>` prices a deploy first.

The web app is one HTML file (viem + @polkadot/api from esm.sh). Serve `web/` with any static server;
deploy with `cd web && npx vercel deploy --prod`.

## Versions

- **v1** is live on the V3 testnet (below). The web app talks to it.
- **v2** (`contracts/src`, 9 tests) adds anti-sybil voting: `upvote` reverts `NotEligible()` unless the
  voter has a stake (posted a bounty, tipped, won an award) or wrote a fix an eligible voter upvoted.
  Answering alone earns nothing, so spam answers can't farm votes. Not deployed yet:
  `pdk simulate --deploy` prices it at ~143 tPOT (fresh bytecode pays the code deposit).
  It is meant to go straight to Mainnet V3. Until then the web app applies a softer version
  of the same rule when ranking.

## Live on the V3 testnet

`0xfDdf91c7a52Eb4dc47cB1D142b4b2a81ab8ae22e` (chain 420420777), deployed 2026-12-14 in tx
`0xb390428e…b589`. Full lifecycle verified on-chain from two independent accounts:

| Step | Tx |
|---|---|
| postBounty (1 tPOT) | `0xc86cc74c7fb9383cdbed48a061572bd914959766d0019b867a243795b64d980e` |
| answer (helper) | `0x6758f4e62dc2939540aeafdee61413e5b22867db38460db378f634eaa3d92d5a` |
| award → helper paid | `0x18ffc674330fbe8edc6be8dc86a8fbf507eb8842cf4762167c8743c806eacf6e` |
| submitFix (helper) | `0x78f465890ab559245ac420940838c5a2d23acf05928bca8d14d1edef4b2a0237` |
| upvote | `0x32eae4fc535d1f8c16ebd38f63ae6aea3c20fbf25fa5d4aec80329a3d9117f71` |
| tip 0.5 tPOT → author | `0x839bfbe0e2693aac187f8e74e295c19fdb845bb36dae041a381fbd9845b52f60` |

Costs to budget: deploying took ~140 tPOT (mostly the code storage deposit), and each
storage-writing call takes ~2.4 tPOT. An account holding less than its gas limit × gas price
gets `1010 Invalid Transaction` from the pool, not a revert, so fund helpers with ≥5 tPOT.

Portaldot V3 (pallet-revive) accepts plain EVM bytecode via its eth-rpc, so stock
solc/Foundry works; no resolc needed. Before deploying, map the deployer once:
`pdk call Revive map_account --from <key URI> --node testnet`.

## Wallets

- **Portaldot Wallet** (Chrome extension `cpdecang…`): a polkadot-js-style extension that injects
  `window.injectedWeb3["portaldot extension"]`, a Substrate signer with no EVM provider. The Hub
  therefore sends writes as the `revive.call(dest, value, weight_limit, storage_deposit_limit, data)`
  extrinsic. The first write is batched with `revive.map_account()` (`utility.batch_all`). In the
  contract, `msg.sender` is the account's revive address `keccak256(AccountId32)[12..]`.
  `value` is in native units (14 decimals), while `msg.value` uses 18.
  Encoding was verified against the live V3 runtime (`paymentInfo` ≈ 0.019 tPOT for map + call).
- **MetaMask / any EIP-1193 wallet**: talks to the eth-rpc directly (chain 420420777).

## Cross-chain: fund a bounty from BSC via iBridge

Most POT liquidity sits on BSC as WPOT (`0x123b…a999`). To post a bounty with it:

1. Bridge WPOT → POT at [bridge.portaldot.dev](https://bridge.portaldot.dev). Under the hood
   the bridge takes a transfer to its regulatory address, then an `/api/bridge/apply`
   order. Fee is 5 POT on BSC → Portaldot and 1 POT on the way back, with a 500 WPOT
   cap per transfer (live values: `bridge-api.portaldot.dev/api/config`).
2. The POT lands on your Portaldot account. Its EVM side is the account's mapped H160
   (`revive.map_account` once), which the Hub uses.
3. Post the bounty on FailLens. A helper who wins can bridge the payout back to BSC the same way.

ponytail: this is a documented flow, not an in-app bridge widget. Embed the bridge
once its apply API is documented for third parties (it is JWT-gated today).
