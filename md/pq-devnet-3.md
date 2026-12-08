# pq-devnet-3 spec

:::info
:mega: pq-devnet-3 target launch date: TBD
:::

:::info
:checkered_flag: **Scope.** Single-layer XMSS without caching, aggregate proofs over WOOF on waggle, no consensus rule on which XMSS leaf a message is signed at, and PQ built on top of Heze.
:::

:::warning
Draft. Scope is from the PQ breakout call on 04.12. Commits marked tentative are the current heads, not final pins.
:::

## Targets

| Component | Target |
|-----------|--------|
| Consensus spec | [`ethereum/consensus-specs@2f2bf712`](https://github.com/ethereum/consensus-specs/commit/2f2bf7128c2431f947d4c605fbeda819b9301212) (`pq` branch, tentative; still two-layer, `XMSS_SIGNATURE_SIZE = 2404`) |
| leanVM | [bindings 0.21.0 `@a40855fd`](https://github.com/leanEthereum/leanVM/pull/1021) (single-layer XMSS, tentative) |
| Aggregate proof transport | WOOF v1, [EIP-8529](https://github.com/ethereum/EIPs/pull/12792) (commit TBD) |
| Base protocol | waggle v1, [libp2p/specs#732](https://github.com/libp2p/specs/pull/732) (commit TBD) |
| Seed derivation | [ERC-8517](https://github.com/ethereum/ERCs/blob/c431c06599b67dc7cd8385339b930fef0dfad507/ERCS/erc-8517.md) |
| Keystore | [ERC-8519](https://github.com/ethereum/ERCs/blob/c3874cb53668850bddb0409aa4e27bfcfa0670e9/ERCS/erc-8519.md) |
| Telemetry | [`ethDreamer/pq-measurement-spec`](https://github.com/ethDreamer/pq-measurement-spec) (version TBD, needs waggle events) |
| Execution layer | TBD |

## Changes since pq-devnet-2

| Change | pq-devnet-2 | pq-devnet-3 |
|--------|-------------|-------------|
| XMSS | Two layers, 2,404 byte signature | One layer, lifetime 2^32, no cached top layer. Signature about 1.5 KB (a 1 KB variant exists, size TBD) |
| Leaf rule | Leaf fixed by the slot or epoch of the message | Signature carries its leaf index, any leaf verifies; leaf choice moves to the honest validator guide ([`9e6a7e4c`](https://github.com/ethereum/consensus-specs/commit/9e6a7e4c6), [`0e087acf`](https://github.com/ethereum/consensus-specs/commit/0e087acfa)) |
| Aggregate proofs | gossipsub `beacon_aggregate_and_proof` (WOOF tested on the two `pq-devnet-2-waggle*` networks) | WOOF over waggle only |
| Fork lineage | PQ ← EIP8483 ← Gloas | PQ ← EIP8483 ← Heze ← Gloas ([`2f2bf712`](https://github.com/ethereum/consensus-specs/commit/2f2bf7128)) |
| Legacy deposits | Skip the churn | Go through the churn ([`ff45dcf0`](https://github.com/ethereum/consensus-specs/commit/ff45dcf0a)) |
| Attestation rewards | | Only validators that signed are credited ([`a5459504`](https://github.com/ethereum/consensus-specs/commit/a54595042)) |
| `MetaData` / ENR | `syncnets` present | `syncnets` removed ([`36dccb51`](https://github.com/ethereum/consensus-specs/commit/36dccb51d)) |

Heze at this commit is EIP-8015 (remove `deposit` and `eth1data` fields) and EIP-8365 (disallow new `0x00` validators). EIP-7805 is no longer part of Heze ([PR-5927](https://github.com/ethereum/consensus-specs/pull/5927)).

## Fork schedule

| Fork | Version | Epoch |
|------|---------|-------|
| Gloas | `GLOAS_FORK_VERSION` | 0 |
| Heze | `HEZE_FORK_VERSION` | 0 |
| EIP8483 | `EIP8483_FORK_VERSION` | 0 |
| PQ | `PQ_FORK_VERSION` | 0 |

## Open

- Single-layer XMSS in the consensus spec: signature size and container changes.
- Key generation: leanVM generates a leaf range (`LeanXmssExpandedSecretKey::pruned`), cost is proportional to the range, about 1 h for the full 2^32. Range per validator TBD.
- Key file formats (`.bin`, `.vrf`, `.xmss`) and whether ERC-8517 / ERC-8519 need changes for one layer.
- WOOF and waggle commits, `PUSH_PHASE` and `REQUEST_DELAY` values, taken from the `pq-devnet-2-waggle*` results.
- Validator and node counts.
- PQ at genesis or a fork transition from Heze.

## Tooling

| Tool | Needed |
|------|--------|
| Genesis generator | Heze in the fork lineage, single-layer keys |
| Genesis state (`eth-beacon-genesis`) | PQ state on top of Heze |
| go-eth2-client | Spec sync to the pinned commit |
| Key generator (`eth2-val-tools`) | leanVM 0.21.0, leaf range flag |
| ethereum-package | Heze + PQ schedule, new key files |
| dora | Single-layer signature size, Heze types |

## PRs

- [PR-12792 - Add EIP: Fast leanVM Proof Broadcast (WOOF)](https://github.com/ethereum/EIPs/pull/12792) Open :exclamation:
- [PR-732 - waggle: initial version](https://github.com/libp2p/specs/pull/732) Open :exclamation:
- [PR-1021 - chore(main): release bindings 0.21.0](https://github.com/leanEthereum/leanVM/pull/1021) Merged :heavy_check_mark:
- [PR-5927 - Remove EIP-7805 from Heze](https://github.com/ethereum/consensus-specs/pull/5927) Merged :heavy_check_mark:

---

Previous devnet: https://notes.ethereum.org/@ethpandaops/pq-devnet-2
