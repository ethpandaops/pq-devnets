# pq-devnet-5 spec

:::info
:mega: pq-devnet-5 target launch date: TBD
:::

:::info
:checkered_flag: **Scope.** Single-layer XMSS without caching, aggregate proofs over WOOF on waggle, no consensus rule on which XMSS leaf a message is signed at, and PQ built on top of Heze. MaxEB stays at 2048 ETH (`MAX_EFFECTIVE_BALANCE_ELECTRA`) for now.
:::

:::warning
Draft. Scope is from the PQ breakout call on 04.12. Commits marked tentative are the current heads, not final pins.
:::

## Targets

| Component | Target |
|-----------|--------|
| Consensus spec | [`ethereum/consensus-specs@eda0e51e`](https://github.com/ethereum/consensus-specs/commit/eda0e51e7ff0411b57e2947a285225c4f5ad059a) (`pq-orbit` branch, tentative; single-layer leanXMSS at 160 bits, `XMSS_SIGNATURE_SIZE = 2264`) |
| leanVM | [bindings 0.24.0-beta.1 `@bf2fbc09`](https://github.com/leanEthereum/leanVM/tree/bindings-v0.24.0-beta.1) (single-layer XMSS at 160 bits, tentative) |
| Aggregate proof transport | WOOF v1, [EIP-8529](https://github.com/ethereum/EIPs/pull/12792) (commit TBD) |
| Base protocol | waggle v1, [libp2p/specs#732](https://github.com/libp2p/specs/pull/732) (commit TBD) |
| Seed derivation | [ERC-8517](https://github.com/ethereum/ERCs/blob/c431c06599b67dc7cd8385339b930fef0dfad507/ERCS/erc-8517.md) |
| Keystore | [ERC-8519](https://github.com/ethereum/ERCs/blob/c3874cb53668850bddb0409aa4e27bfcfa0670e9/ERCS/erc-8519.md) |
| Telemetry | [`ethDreamer/pq-measurement-spec`](https://github.com/ethDreamer/pq-measurement-spec) (version TBD, needs waggle events) |
| Execution layer | TBD |

## Changes since pq-devnet-2

| Change | pq-devnet-2 | pq-devnet-5 |
|--------|-------------|-------------|
| XMSS | Two layers, 2,404 byte signature | One layer at 160 bits, lifetime 2^32, no cached top layer. 2,264 byte signature, 40 byte public key and VRF root |
| Leaf rule | Leaf fixed by the slot or epoch of the message | Signature carries its leaf index, any leaf verifies; leaf choice moves to the [honest validator guide](https://github.com/ethereum/consensus-specs/blob/eda0e51e7ff0411b57e2947a285225c4f5ad059a/specs/_features/pq/validator.md) |
| Aggregate proofs | gossipsub `beacon_aggregate_and_proof` (WOOF tested on pq-devnet-3 and pq-devnet-4) | WOOF over waggle only |
| Fork lineage | PQ ← EIP8483 ← Gloas | PQ ← Heze (with EIP-8483) ← Gloas |
| Attesting set | | Core of 7,168 and orbit of 1,024 validators, 8,192 attesting per epoch ([`fb56b74f`](https://github.com/ethereum/consensus-specs/commit/fb56b74f16)) |
| Legacy deposits | Skip the churn | Go through the churn |
| Attestation rewards | | Only validators that signed are credited |
| `MetaData` / ENR | `syncnets` present | `syncnets` removed |

Heze at this commit is EIP-8015 (remove `deposit` and `eth1data` fields), EIP-8365 (disallow new `0x00` validators) and EIP-8483 (PQ material registration). EIP-7805 is no longer part of Heze ([PR-5927](https://github.com/ethereum/consensus-specs/pull/5927)).

## Fork schedule

| Fork | Version | Epoch |
|------|---------|-------|
| Gloas | `GLOAS_FORK_VERSION` | 0 |
| Heze | `HEZE_FORK_VERSION` | 0 |
| PQ | `PQ_FORK_VERSION` | 0 |

## Open

- Key generation: leanVM generates a leaf range (`LeanXmssExpandedSecretKey::pruned`), cost is proportional to the range, about 1 h for the full 2^32. Range per validator TBD.
- Key file formats (`.bin`, `.vrf`, `.xmss`) and whether ERC-8517 / ERC-8519 need changes for one layer.
- WOOF and waggle commits, `PUSH_PHASE` and `REQUEST_DELAY` values, taken from the pq-devnet-3 and pq-devnet-4 results.
- Validator and node counts.
- PQ at genesis or a fork transition from Heze.

## Tooling

| Tool | Needed |
|------|--------|
| Genesis generator | Heze in the fork lineage, single-layer keys |
| Genesis state (`eth-beacon-genesis`) | PQ state on top of Heze |
| go-eth2-client | Spec sync to the pinned commit |
| Key generator (`eth2-val-tools`) | leanVM 0.24.0-beta.1, leaf range flag ([eth2-val-tools#4](https://github.com/ethpandaops/eth2-val-tools/pull/4)) |
| ethereum-package | Heze + PQ schedule, new key files |
| dora | Single-layer signature size, Heze types |

## PRs

- [PR-12792 - Add EIP: Fast leanVM Proof Broadcast (WOOF)](https://github.com/ethereum/EIPs/pull/12792) Open :exclamation:
- [PR-732 - waggle: initial version](https://github.com/libp2p/specs/pull/732) Open :exclamation:
- [PR-4 - feat: leanVM 0.24.0-beta.1 keys at 160 bits](https://github.com/ethpandaops/eth2-val-tools/pull/4) Open :exclamation:
- [PR-5927 - Remove EIP-7805 from Heze](https://github.com/ethereum/consensus-specs/pull/5927) Merged :heavy_check_mark:
- [PR-6005 - Use the leanVM 0.24 sizes for keys, roots and signatures](https://github.com/ethereum/consensus-specs/pull/6005) Merged :heavy_check_mark:

---

Previous devnet: https://notes.ethereum.org/@ethpandaops/pq-devnet-4
