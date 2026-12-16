# orb-devnet-1 spec

:::info
:mega: orb-devnet-1 target launch date: TBD
:::

:::info
:checkered_flag: **Scope.** Orbit consensus on a gossipsub network, Gloas at genesis, then a **Heze (Hegotá)** fork and a **PQ (orbit)** fork transition. Between the two forks every validator submits its leanVM 0.24.0 XMSS key to the EIP-8483 PQ registration contract; the registrations are dequeued at the PQ fork and the orbit core is built from the validators' effective balances in the same upgrade. Genesis has a wide spread of effective balances. MaxEB stays at 2,048 ETH (`MAX_EFFECTIVE_BALANCE_ELECTRA`).
:::

:::warning
Draft. Commits marked tentative are the current heads, not final pins.
:::

## Targets

| Component | Target |
|-----------|--------|
| Orbit consensus spec | [`ethereum/consensus-specs@pq-orbit`](https://github.com/ethereum/consensus-specs/tree/pq-orbit) ([`eda0e51e`](https://github.com/ethereum/consensus-specs/commit/eda0e51e7ff0411b57e2947a285225c4f5ad059a), tentative; `CORE_SIZE` 7,168, `ORBIT_SIZE` 1,024) |
| Orbit EIP | [EIP-8558](https://github.com/ethereum/EIPs/blob/92808c5065daa5690cd46c1e6973bd30e8ae6be2/EIPS/eip-8558.md) (still lists `CORE_SIZE` 6,144, `ORBIT_SIZE` 2,048 and 8,192 ETH MaxEB; orb-devnet-1 follows `pq-orbit`) |
| leanVM | [`bindings-v0.24.0`](https://github.com/leanEthereum/leanVM/releases/tag/bindings-v0.24.0) (`8b49ee6b`), single-layer leanXMSS at 160 bits |
| Networking | gossipsub (no WOOF / waggle) |
| PQ registration contract | EIP-8483 with 80-byte `pq_data` ([PR-12927](https://github.com/ethereum/EIPs/pull/12927)), [sys-asm#62](https://github.com/ethereum/sys-asm/pull/62) (tentative `bc5fa024`): 2,394-byte registrations (48 B BLS pubkey, 80 B `pq_data`, 2 B `sweep_threshold`, 2,264 B leanXMSS proof of possession at any leaf), 0.0005 ETH fee, up to 1,024 dequeued per block |
| Telemetry | [`ethDreamer/pq-measurement-spec`](https://github.com/ethDreamer/pq-measurement-spec) `cl`, `orbit` and `cl-attestation` profiles (version TBD) |
| Execution layer | Bogota with the sys-asm#62 contracts and the 0.24 lean-xmss verifier. `hegota-devnet-0` geth (used by orb-devnet-0) has the devnet-0 contracts with 144-bit checks, and `hegota-devnet-1` stays on leanVM 0.23, so neither can take these registrations; EL branch TBD |

## Changes since orb-devnet-0

| Change | orb-devnet-0 | orb-devnet-1 |
|--------|--------------|--------------|
| Fork schedule | Gloas, Heze and PQ at genesis | Gloas at genesis, Heze and PQ as fork transitions |
| PQ keys | All PQ material in genesis | Registered through the EIP-8483 contract after Heze, dequeued at the PQ fork |
| Registration contract | sys-asm#60 devnet-0 (72 B `pq_data`, 144-bit checks) | sys-asm#62 (80 B `pq_data`, 0.24 verifier) |
| Orbit core | Computed at genesis | Computed in `upgrade_to_pq` (`initialize_attesting_sets`) from the effective balances at the fork |
| Effective balances | 8,000 high (1,000–2,000 ETH) and 16,000 low (32–100 ETH) | Wide spread across 32–2,048 ETH (distribution TBD) |

## Fork schedule

| Fork | Epoch |
|------|-------|
| Gloas | 0 |
| Heze (Hegotá, EL Bogota) | TBD |
| PQ (orbit) | TBD, after every registration is finalized |

At the PQ fork `upgrade_to_pq` first drops every registration written after the finalized slot (`remove_unfinalized_pq_registrations`), then sets each registered validator's XMSS pubkey and VRF root from its `pq_data`. **A validator without a finalized registration at the fork is exited.** `initialize_attesting_sets` then ranks the remaining active validators by `get_core_rank` (effective balance) into a core of `CORE_SIZE` and draws the orbit from the rest.

## Genesis validators

All `0x02` compounding with effective balances spread across 32–2,048 ETH, interleaved so every node's key range gets the full spread. The distribution must put the core cut-off well inside the range and leave a large orbit pool; exact groups TBD.

## Open

- Heze and PQ fork epochs. The registration rate is bounded by gas (each request is a 2,394-byte call plus an on-chain leanXMSS verification); the PQ fork must come after the last registration is finalized.
- EB distribution and validator count.
- Registration submitter: a tool that signs the proof of possession with each validator's 0.24 key and sends the requests with the fee.
- EL branches with the sys-asm#62 bytecode and the 0.24 verifier.

## Tooling

| Tool | Needed |
|------|--------|
| Genesis generator | Gloas genesis with Heze and PQ fork epochs, BLS-only genesis keys, per-validator balances |
| Key generator (`eth2-val-tools`) | leanVM 0.24.0 keys and registration payloads ([eth2-val-tools#5](https://github.com/ethpandaops/eth2-val-tools/pull/5)) |
| Registration submitter | Submits every validator's registration after Heze |
| ethereum-package | Heze and PQ (orbit) fork transitions, registration step between them, per-validator balances |
| dora | Registration queue and dequeue, core and orbit after the fork |

## Clients

| Layer | Client | Branch |
|-------|--------|--------|
| CL | Lodestar | `ChainSafe/lodestar@orb-devnet-1` (not created) |
| CL | Lighthouse | `sigp/lighthouse@orb-devnet-1` (not created) |
| CL | Prysm | `OffchainLabs/prysm@orb-devnet-1` (not created) |
| CL | Teku | `Consensys/teku@orb-devnet-1` (not created) |
| CL | Silver | `gattaca-com/pq-silver@orb-devnet-1` (not created) |

## PRs

- [PR-12927 - Update EIP-8483: 80-byte PQ data and consolidations without PQ material](https://github.com/ethereum/EIPs/pull/12927) Draft :exclamation:
- [PR-62 - Add EIP-8483 PQ registration contracts (devnet-1)](https://github.com/ethereum/sys-asm/pull/62) Draft :exclamation:
- [PR-5 - chore: use the leanVM 0.24.0 release bindings](https://github.com/ethpandaops/eth2-val-tools/pull/5) Open :exclamation:
- [PR-6005 - Use the leanVM 0.24 sizes for keys, roots and signatures](https://github.com/ethereum/consensus-specs/pull/6005) Merged :heavy_check_mark:

---

Previous devnet: https://notes.ethereum.org/@ethpandaops/orb-devnet-0 · Related: [pq-devnet-5](https://notes.ethereum.org/@ethpandaops/pq-devnet-5)
