# Tessera — One Cargo. One Title. One Loan.

Warwick Business School | IB99W0: Blockchain & Distributed Ledger Technologies | Group 13 | MSc Financial Technology

## Purpose

Tessera is an academic proof of concept for a shared electronic bill of lading (eBL) title and financing-claim registry. The contract enforces at most one active financing claim against each registered title within the participating network. It also restricts duplicate title, document hash and cargo identifier registration.

## Interactive simulator

[Launch the Tessera Title Simulator](https://tessera-title-simulator.heroicmallard1.chatgpt.site)

The browser-based demonstration illustrates the title lifecycle, participant roles, legitimate financing and duplicate financing prevention. It is a standalone simulation of the smart contract logic, not a live connection to the Remix VM or a production blockchain.

## Implementation

- `Tessera.sol`: exact original Solidity implementation tested in Remix on 2–3 December 2026.
- Compiler: Solidity 0.8.24+commit.e11b9ed9; Shanghai EVM target; optimisation disabled.
- Test environment: Remix VM (Osaka). No real funds or public blockchain deployment.
- Original local deployment: `0xd9145CCE52D386f254917e481eB44e9943F39138`. This address is meaningful only in the original or correctly restored VM state.
- Original source SHA-256: `b956cfc5772a19debdeb71f2e487ab0c7b168ead2987d67a202d593aec11e2fb`.

## Open in Remix

1. Download the original raw Tessera.sol file from this repository while signed in to GitHub.
2. Open https://app.remix.live/ and create a workspace.
3. Import the Solidity file, compile it with the settings above and select Remix VM (Osaka).
4. For a fresh demonstration, deploy from Administrator with value 0. Register the carrier and both banks.
5. Follow [TESTING.md](TESTING.md) to reproduce the transaction sequence.

A fresh deployment is independent of our saved VM state. To inspect our original completed deployment, use the separately supplied Tessera_Remix_Final_Backup.zip and Remix's workspace restoration feature. The backup is not stored in this repository.

## Lifecycle

UNREGISTERED → AVAILABLE ⇄ PLEDGED

AVAILABLE → SURRENDER_PENDING → RETIRED

Transfer changes the holder while AVAILABLE. RETIRED is terminal. Only the active lender can release a lien. Carrier issuance, holder approval and bank registration enforce institutional permissions.

## Observed validation results

16/16 selected functional transaction tests passed: seven legitimate operations accepted, nine prohibited operations reverted. Deployment, institutional registrations and read-only calls are excluded from this count. See TESTING.md for the original test sequence and expected outcomes.

## Scope and limitations

This is a local EVM functional proof of concept, not an audited production system, legally recognised eBL, ERC-721 token implementation, or deployed Hyperledger Besu network. The administrator manages institutional roles in this prototype. Commercial architecture proposes independently governed permissioned validators, external eBL integration and off-chain cargo verification; these are not implemented here. The registry cannot prevent financing outside participating systems or authenticate physical cargo by itself. Loan amounts are illustrative and are not transferred or recorded by this contract.

Academic group work. Keep access restricted to authorised collaborators before submission.
