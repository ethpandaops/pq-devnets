# pq-devnet-5 spec

:::info
:mega: pq-devnet-5 target launch date: TBD
:::

:::info
:checkered_flag: **Scope.** WOOF aggregate proofs over waggle (announce and pull) instead of gossipsub, Gloas at genesis, then a **Heze (Hegotá)** fork and a **PQ** fork transition. Between the two forks every validator submits its leanVM 0.24.0 XMSS key to the EIP-8483 PQ registration contract; the registrations are dequeued into the validator set at the PQ fork. MaxEB stays at 2,048 ETH (`MAX_EFFECTIVE_BALANCE_ELECTRA`).
:::

:::warning
Draft. Commits marked tentative are the current heads, not final pins. The orbit consensus (`pq-orbit`) moved to [orb-devnet-1](https://notes.ethereum.org/@ethpandaops/orb-devnet-1).
:::

## Targets

| Component | Target |
|-----------|--------|
| Consensus spec | [`ethereum/consensus-specs@pq`](https://github.com/ethereum/consensus-specs/tree/pq) ([`4aa9b2e5`](https://github.com/ethereum/consensus-specs/commit/4aa9b2e5dcb4062f6314ec48a780c80ff5673287), tentative; leanVM 0.24 sizes, `XMSS_SIGNATURE_SIZE = 2264`) |
| leanVM | [`bindings-v0.24.0`](https://github.com/leanEthereum/leanVM/releases/tag/bindings-v0.24.0) (`8b49ee6b`), single-layer leanXMSS at 160 bits |
| Aggregate proof transport | WOOF v1, [EIP-8529](https://github.com/ethereum/EIPs/pull/12792) (tentative `2d8a5963`) |
| Base protocol | waggle v1 (announce and pull), [libp2p/specs#732](https://github.com/libp2p/specs/pull/732) (tentative `9328b68f`) |
| PQ registration contract | EIP-8483 with 80-byte `pq_data` ([PR-12927](https://github.com/ethereum/EIPs/pull/12927)), [sys-asm#62](https://github.com/ethereum/sys-asm/pull/62) (tentative `bc5fa024`): 2,394-byte registrations (48 B BLS pubkey, 80 B `pq_data`, 2 B `sweep_threshold`, 2,264 B leanXMSS proof of possession at any leaf), 0.0005 ETH fee, up to 1,024 dequeued per block, PoP checked by `STATICCALL` to the [`ethereum/lean-xmss`](https://github.com/ethereum/lean-xmss) verifier |
| Seed derivation | [ERC-8517](https://github.com/ethereum/ERCs/blob/c431c06599b67dc7cd8385339b930fef0dfad507/ERCS/erc-8517.md) |
| Keystore | [ERC-8519](https://github.com/ethereum/ERCs/blob/c3874cb53668850bddb0409aa4e27bfcfa0670e9/ERCS/erc-8519.md) |
| Telemetry | [`ethDreamer/pq-measurement-spec`](https://github.com/ethDreamer/pq-measurement-spec) (version TBD, needs waggle events) |
| Execution layer | Bogota with the sys-asm#62 contracts and the 0.24 lean-xmss verifier. `hegota-devnet-1` stays on leanVM 0.23 (36 B keys), so its EL builds cannot take these registrations; EL branch TBD |

## Fork schedule

| Fork | Epoch |
|------|-------|
| Gloas | 0 |
| Heze (Hegotá, EL Bogota) | TBD |
| PQ | TBD, after every registration is in the state |

Validators start with BLS keys only. After Heze, each validator sends its registration to the contract; the EL emits them as `VALIDATOR_PQ_REGISTRATION_REQUEST_TYPE` (`0x05`) requests and the CL stores them in `validator_pq_registrations`. At the PQ fork `upgrade_to_pq` sets every registered validator's XMSS pubkey and VRF root from its `pq_data`. **A validator without a registration at the fork is exited** (legacy keys derived from its BLS pubkey, withdrawable after at most `UNREGISTERED_VALIDATOR_WITHDRAWABILITY_DELAY`), so the gap between the forks must fit every genesis validator's registration.

## Changes since pq-devnet-2

| Change | pq-devnet-2 | pq-devnet-5 |
|--------|-------------|-------------|
| XMSS | Two layers, 2,404 byte signature | One layer at 160 bits, 2,264 byte signature, 40 byte public key and VRF root |
| Leaf rule | Leaf fixed by the slot or epoch of the message | Signature carries its leaf index, any leaf verifies |
| Aggregate proofs | gossipsub `beacon_aggregate_and_proof` (WOOF tested on pq-devnet-3 and pq-devnet-4) | WOOF over waggle only |
| Fork lineage | PQ ← EIP8483 ← Gloas | PQ ← Heze ← Gloas |
| PQ keys | In genesis | Registered through the EIP-8483 contract after Heze, dequeued at the PQ fork |
| `MetaData` / ENR | `syncnets` present | `syncnets` removed |

## Open

- Heze and PQ fork epochs. The registration rate is bounded by gas (each request is a 2,394-byte call plus an on-chain leanXMSS verification), not by the 1,024 per block dequeue limit; the gap follows from the validator count.
- Registration submitter: a tool that signs the proof of possession with each validator's 0.24 key and sends the requests with the fee.
- EL branches with the sys-asm#62 bytecode and the 0.24 verifier.
- WOOF and waggle commits, `PUSH_PHASE` and `REQUEST_DELAY` values, taken from the pq-devnet-3 and pq-devnet-4 results.
- Validator and node counts.

## Tooling

| Tool | Needed |
|------|--------|
| Genesis generator | Gloas genesis with Heze and PQ fork epochs, BLS-only genesis keys |
| Key generator (`eth2-val-tools`) | leanVM 0.24.0 keys and registration payloads ([eth2-val-tools#5](https://github.com/ethpandaops/eth2-val-tools/pull/5)) |
| Registration submitter | Submits every validator's registration after Heze |
| go-eth2-client | `pq` spec branch, Heze registration requests |
| ethereum-package | Heze and PQ fork transitions, registration step between them |
| dora | Registration queue and dequeue, single-layer signature size |

## Clients

| Layer | Client | Branch |
|-------|--------|--------|
| CL | Silver | [`gattaca-com/pq-silver@pq-devnet-5`](https://github.com/gattaca-com/pq-silver/tree/pq-devnet-5) (`e935ae67`) |
| CL | Caplin (Erigon) | [`erigontech/erigon@pq-devnet-5`](https://github.com/erigontech/erigon/tree/pq-devnet-5) (`0e218a5d`) |

## PRs

- [PR-12792 - Add EIP: Fast leanVM Proof Broadcast (WOOF)](https://github.com/ethereum/EIPs/pull/12792) Draft :exclamation:
- [PR-732 - waggle: initial version](https://github.com/libp2p/specs/pull/732) Open :exclamation:
- [PR-12927 - Update EIP-8483: 80-byte PQ data and consolidations without PQ material](https://github.com/ethereum/EIPs/pull/12927) Draft :exclamation:
- [PR-62 - Add EIP-8483 PQ registration contracts (devnet-1)](https://github.com/ethereum/sys-asm/pull/62) Draft :exclamation:
- [PR-5 - chore: use the leanVM 0.24.0 release bindings](https://github.com/ethpandaops/eth2-val-tools/pull/5) Open :exclamation:
- [PR-6006 - Use the leanVM 0.24 sizes for keys, roots and signatures](https://github.com/ethereum/consensus-specs/pull/6006) Merged :heavy_check_mark:

---

Previous devnet: https://notes.ethereum.org/@ethpandaops/pq-devnet-4 · Related: [orb-devnet-1](https://notes.ethereum.org/@ethpandaops/orb-devnet-1)
