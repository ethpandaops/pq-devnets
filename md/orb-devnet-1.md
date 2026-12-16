# orb-devnet-1 spec

:::info
:mega: orb-devnet-1 target launch date: TBD
:::

:::info
:checkered_flag: **Scope.** Rehearsal of the Hegotá → Izar migration: orbit consensus on gossipsub, Gloas at genesis, **Heze at epoch 1, PQ (orbit) at epoch 5**. In between, validators register leanVM 0.24.0 XMSS keys, set sweep thresholds and mass-consolidate through the EIP-8483 contract; the PQ fork applies all of it, moves validators to the new record (execution address and sweep threshold instead of withdrawal credentials) and builds the core from the resulting effective balances. **MaxEB 8,192 ETH.**
:::

:::warning
Draft. Commits marked tentative are the current heads, not final pins.
:::

## Targets

| Component | Target |
|-----------|--------|
| Orbit consensus spec | [`ethereum/consensus-specs@pq-orbit`](https://github.com/ethereum/consensus-specs/tree/pq-orbit) ([`eda0e51e`](https://github.com/ethereum/consensus-specs/commit/eda0e51e7ff0411b57e2947a285225c4f5ad059a), tentative; `CORE_SIZE` 7,168, `ORBIT_SIZE` 1,024) |
| Orbit EIP | [EIP-8558](https://github.com/ethereum/EIPs/blob/92808c5065daa5690cd46c1e6973bd30e8ae6be2/EIPS/eip-8558.md) (still lists `CORE_SIZE` 6,144, `ORBIT_SIZE` 2,048; orb-devnet-1 follows `pq-orbit`) |
| Registrations at the fork | Consolidations and sweep thresholds ([PR-5989](https://github.com/ethereum/consensus-specs/pull/5989)), new validator record ([PR-6008](https://github.com/ethereum/consensus-specs/pull/6008)), both drafts on `pq-orbit` |
| MaxEB | 8,192 ETH as the sweep threshold cap; `pq-orbit` is at 2,048 since `c49bb00d` and PR-6008 caps at 2,048, so this needs a spec change |
| leanVM | [`bindings-v0.24.0`](https://github.com/leanEthereum/leanVM/releases/tag/bindings-v0.24.0) (`8b49ee6b`), single-layer leanXMSS at 160 bits |
| PQ registration contract | EIP-8483 with 80-byte `pq_data` ([PR-12927](https://github.com/ethereum/EIPs/pull/12927)), [sys-asm#62](https://github.com/ethereum/sys-asm/pull/62) (tentative `bc5fa024`): 2,394-byte registrations (48 B BLS pubkey, 80 B `pq_data`, 2 B `sweep_threshold`, 2,264 B leanXMSS proof of possession at any leaf), 0.0005 ETH fee, up to 1,024 dequeued per block |
| Telemetry | Same as orb-devnet-0: [`ethDreamer/pq-measurement-spec@fbd01887`](https://github.com/ethDreamer/pq-measurement-spec/tree/fbd01887), wire `eth.telemetry/0.6`, `cl`, `orbit` and `cl-attestation` profiles |
| Execution layer | Bogota with the sys-asm#62 contracts and the 0.24 lean-xmss verifier, branch TBD |

## Changes since orb-devnet-0

| Change | orb-devnet-0 | orb-devnet-1 |
|--------|--------------|--------------|
| Fork schedule | Gloas, Heze and PQ at genesis | Gloas at genesis, Heze and PQ as fork transitions |
| PQ keys | All PQ material in genesis | Registered through the EIP-8483 contract after Heze, dequeued at the PQ fork |
| Registration contract | sys-asm#60 devnet-0 (72 B `pq_data`, 144-bit checks) | sys-asm#62 (80 B `pq_data`, 0.24 verifier) |
| Orbit core | Computed at genesis | Computed at the PQ fork from the effective balances after consolidation |
| Validator record | Withdrawal credentials | Execution address and sweep threshold |
| MaxEB | 2,048 ETH | 8,192 ETH |
| Effective balances | 8,000 high (1,000–2,000 ETH) and 16,000 low (32–100 ETH) | Wide spread at genesis, reshaped by mass consolidation at the fork |

## Fork schedule

| Fork | Epoch |
|------|-------|
| Gloas | 0 |
| Heze (Hegotá, EL Bogota) | 1 |
| PQ (orbit) | 5 |

Only finalized registrations count, so every request has to be processed by the first slot of epoch 3: **two epochs, about 64 blocks**, for all registrations, consolidations and sweep threshold changes. At 1,024 dequeued per block that caps the devnet at about 65,000 requests, less any missed slots. **A validator without a finalized registration at the fork is exited.**

## Genesis validators

All `0x02` compounding, effective balances spread across 32–2,048 ETH and interleaved across nodes, with withdrawal addresses the registration tooling controls. A small set on `0x00` / `0x01` to cover the exit cases. Distribution TBD.

## Open

- Validator count, bounded by the 64-block window.
- EB distribution and the consolidation plan that turns it into the core.
- Spec: PR-5989 / PR-6008 merged into `pq-orbit`, MaxEB 8,192.
- EL branches.

## Tests

All of these run in the window between Heze and the PQ fork, so a Gloas-genesis network checks the whole migration in one go.

| Case | Expected at the PQ fork |
|------|-------------------------|
| Registration with a valid proof | Validator gets its XMSS key and VRF root |
| Registration with a custom sweep threshold (below, at and above 2,048 ETH, up to 8,192) | Threshold becomes the validator's MaxEB |
| Out-of-range or zero sweep threshold | Default threshold |
| Re-registration (new key, new threshold) | Last write wins |
| Consolidation `A → T`, `T` registered | `A`'s balance moves into `T` without churn, `T`'s threshold is raised to hold it, `A` exits |
| Many sources into one target (mass consolidation) | All applied in queue order until `T` would exceed its threshold, the rest exit unregistered |
| Chain `A → B`, `B → C` | Only `B → C` applies, `A` exits |
| Consolidation into an unregistered or exiting target | Source exits |
| Request from an address that does not control the validator | Ignored |
| Duplicate PQ key across validators | Second registration ignored |
| No registration, 0x00 credentials, or request after the cut-off | Validator exits |
| Pending EL consolidation or withdrawal across the fork | Processed as specified, no double counting |

The registrations are queued from genesis: the contract takes requests before Heze and releases up to 1,024 per block from the first Heze block. Registration gas and throughput are measured on this devnet.

## Hosts

DigitalOcean `c-4-intel` / `c-8-intel` (or Hetzner CPX in Europe and Singapore), never plain `c-N` or shared sizes: leanVM needs AVX-512 with GFNI and VPCLMULQDQ, checked on every host after provisioning.

## Tooling

| Tool | Needed |
|------|--------|
| Genesis generator | Gloas genesis with Heze at 1 and PQ at 5, BLS-only genesis keys, per-validator balances, registration contract in the genesis allocation |
| Key generator (`eth2-val-tools`) | leanVM 0.24.0 keys and registration payloads ([eth2-val-tools#5](https://github.com/ethpandaops/eth2-val-tools/pull/5)) |
| Registration submitter | Registrations, consolidations and sweep thresholds from genesis on; assertoor tests for every case below |
| ethereum-package | Heze and PQ (orbit) fork transitions, registration step between them, per-validator balances |
| dora | Registration queue and dequeue, consolidations, sweep thresholds, core and orbit after the fork |

## Clients

| Layer | Client | Branch |
|-------|--------|--------|
| CL | Lodestar | `ChainSafe/lodestar@orb-devnet-1` (not created) |
| CL | Lighthouse | `sigp/lighthouse@orb-devnet-1` (not created) |
| CL | Prysm | `OffchainLabs/prysm@orb-devnet-1` (not created) |
| CL | Teku | `Consensys/teku@orb-devnet-1` (not created) |
| CL | Silver | `gattaca-com/pq-silver@orb-devnet-1` (not created) |

## PRs

- [PR-5989 - Pq orbit registration consolidations](https://github.com/ethereum/consensus-specs/pull/5989) Draft :exclamation:
- [PR-6008 - Replace withdrawal credentials in the PQ `Validator`](https://github.com/ethereum/consensus-specs/pull/6008) Draft :exclamation:
- [PR-12927 - Update EIP-8483: 80-byte PQ data and consolidations without PQ material](https://github.com/ethereum/EIPs/pull/12927) Draft :exclamation:
- [PR-62 - Add EIP-8483 PQ registration contracts (devnet-1)](https://github.com/ethereum/sys-asm/pull/62) Draft :exclamation:
- [PR-5 - chore: use the leanVM 0.24.0 release bindings](https://github.com/ethpandaops/eth2-val-tools/pull/5) Open :exclamation:
- [PR-6005 - Use the leanVM 0.24 sizes for keys, roots and signatures](https://github.com/ethereum/consensus-specs/pull/6005) Merged :heavy_check_mark:

---

Previous devnet: https://notes.ethereum.org/@ethpandaops/orb-devnet-0 · Related: [pq-devnet-5](https://notes.ethereum.org/@ethpandaops/pq-devnet-5)
