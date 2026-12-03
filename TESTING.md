# Reproduction and functional validation

## Setup

Compile Tessera.sol using Solidity 0.8.24, Shanghai EVM target, optimiser disabled. Deploy in Remix VM (Osaka) from the Administrator account, value 0. Use six distinct local test accounts: Administrator, Carrier, Trader, Bank A, Bank B and Buyer.

The original test addresses (use your own local addresses if different):

| Role | Address |
|---|---|
| Administrator | 0x5B38Da6a701c568545dCfcB03FcB875f56beddC4 |
| Carrier | 0xAb8483F64d9C6d1EcF9b849Ae677dD3315835cb2 |
| Trader | 0x4B20993Bc481177ec7E8f571ceCaE8A9e22C02db |
| Bank A | 0x78731D3Ca6b7E34aC0F824c42a7cC18A495cabaB |
| Bank B | 0x617F2E2fD72FD9D5503197092aC168c91465E7f2 |
| Buyer | 0x17F6AD8Ef982297579C203069C1DbfFE4348c372 |

From Administrator, call registerCarrier(Carrier), registerBank(Bank A), registerBank(Bank B).

## Test identifiers

| Parameter | bytes32 value |
|---|---|
| TSS-001 (T1) | 0x5453532d30303100000000000000000000000000000000000000000000000000 |
| Document 1 (D1) | 0x546cc17b3220755637d06e3abe2afe5335ab70029c1d526c1fa2d9af5f5a89ab |
| Cargo 1 (C1) | 0x434152474f2d44494553454c2d30303100000000000000000000000000000000 |
| TSS-002 (T2) | 0x5453532d30303200000000000000000000000000000000000000000000000000 |
| Document 2 (D2) | 0xbdd6cb4337ecdccbb855dfe1c828948e9d61fffdcdbbbb38fde93b5bb5a2b218 |
| Cargo 2 (C2) | 0x434152474f2d44494553454c2d30303200000000000000000000000000000000 |

These are synthetic demonstration values, not real cargo records.

## Test sequence

Substitute actual role addresses in the function inputs. The following 16 selected transaction cases passed manually in the original Remix session. This is a reproduction guide, not an automated test suite.

| # | Sender | Function and arguments | Expected outcome |
|---|---|---|---|
| 1 | Carrier | mintTitle(T1,D1,C1,Trader) | Success: AVAILABLE |
| 2 | Trader | authorisePledge(T1,Bank A) | Success: approved bank A |
| 3 | Bank A | pledgeTitle(T1) | Success: PLEDGED, lender A |
| 4 | Bank B | pledgeTitle(T1) | Revert: Title unavailable or already pledged |
| 5 | Trader | transferTitle(T1,Buyer) | Revert: Title cannot be transferred in current state |
| 6 | Bank B | releaseLien(T1) | Revert: Only active lender can release lien |
| 7 | Trader | requestSurrender(T1) | Revert: Title cannot be surrendered in current state |
| 8 | Bank A | releaseLien(T1) | Success: AVAILABLE, lender cleared |
| 9 | Trader | transferTitle(T1,Buyer) | Success: AVAILABLE, holder Buyer |
| 10 | Buyer | requestSurrender(T1) | Success: SURRENDER_PENDING |
| 11 | Carrier | acceptSurrender(T1) | Success: RETIRED |
| 12 | Trader | mintTitle(T2,D2,C2,Trader) | Revert: Unauthorised carrier |
| 13 | Carrier | mintTitle(T2,D1,C2,Trader) | Revert: Document already registered |
| 14 | Carrier | mintTitle(T2,D2,C1,Trader) | Revert: Cargo already registered |
| 15 | Carrier | mintTitle(T1,D1,C1,Trader) | Revert: Title already registered |
| 16 | Bank A | pledgeTitle(T1) | Revert: Title unavailable or already pledged |

After case 4, call getTitle(T1): status 2, Bank A remains lender, Trader remains holder, approvedBank is zero. After case 11 and the remaining negative tests, getTitle(T1) should show status 4 and zero holder/lender/approvedBank; original identifiers and carrier remain. getTitle(T2) should return unregistered status 0 and zero fields.

Status enumeration: 0 UNREGISTERED, 1 AVAILABLE, 2 PLEDGED, 3 SURRENDER_PENDING, 4 RETIRED.

The restored original backup is already at the terminal state. Use a fresh deployment for replay, not the retired title in the completed VM. No real payments, legal title transfer, physical cargo verification or distributed production consensus were tested. The result covers these selected cases only; it is not a security audit.
