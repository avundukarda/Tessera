
 // SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

contract Tessera {

    // 1. Lifecycle states

    enum Status {
        UNREGISTERED,
        AVAILABLE,
        PLEDGED,
        SURRENDER_PENDING,
        RETIRED
    }

    // 2. Electronic title structure

    struct Title {
        bytes32 titleId;
        bytes32 documentHash;
        bytes32 cargoId;
        address carrier;
        address holder;
        address lender;
        address approvedBank;
        Status status;
        uint256 issuedAt;
        uint256 updatedAt;
    }

    // 3. Institutional roles and storage

    address public immutable admin;

    mapping(address => bool) public authorisedCarriers;
    mapping(address => bool) public authorisedBanks;

    mapping(bytes32 => Title) private titles;
    mapping(bytes32 => bool) private usedDocumentHashes;
    mapping(bytes32 => bool) private usedCargoIds;

    // 4. Transaction events

    event CarrierRegistered(address indexed carrier);

    event BankRegistered(address indexed bank);

    event TitleMinted(
        bytes32 indexed titleId,
        address indexed carrier,
        address indexed holder
    );

    event PledgeAuthorised(
        bytes32 indexed titleId,
        address indexed bank
    );

    event PledgeApprovalCancelled(
        bytes32 indexed titleId
    );

    event TitlePledged(
        bytes32 indexed titleId,
        address indexed lender
    );

    event LienReleased(
        bytes32 indexed titleId,
        address indexed lender
    );

    event TitleTransferred(
        bytes32 indexed titleId,
        address indexed previousHolder,
        address indexed newHolder
    );

    event SurrenderRequested(
        bytes32 indexed titleId,
        address indexed holder
    );

    event TitleRetired(
        bytes32 indexed titleId
    );

    // 5. Constructor and access control

    constructor() {
        admin = msg.sender;
    }

    modifier onlyAdmin() {
        require(
            msg.sender == admin,
            "Only administrator"
        );
        _;
    }

    // 6. Institutional registration

    function registerCarrier(address carrier)
        external
        onlyAdmin
    {
        require(
            carrier != address(0),
            "Invalid carrier address"
        );

        require(
            carrier != admin,
            "Administrator cannot be registered"
        );

        require(
            !authorisedCarriers[carrier],
            "Carrier already registered"
        );

        require(
            !authorisedBanks[carrier],
            "Account already registered as bank"
        );

        authorisedCarriers[carrier] = true;

        emit CarrierRegistered(carrier);
    }

    function registerBank(address bank)
        external
        onlyAdmin
    {
        require(
            bank != address(0),
            "Invalid bank address"
        );

        require(
            bank != admin,
            "Administrator cannot be registered"
        );

        require(
            !authorisedBanks[bank],
            "Bank already registered"
        );

        require(
            !authorisedCarriers[bank],
            "Account already registered as carrier"
        );

        authorisedBanks[bank] = true;

        emit BankRegistered(bank);
    }

    // 7. Electronic title issuance

    function mintTitle(
        bytes32 titleId,
        bytes32 documentHash,
        bytes32 cargoId,
        address holder
    ) external {

        require(
            authorisedCarriers[msg.sender],
            "Unauthorised carrier"
        );

        require(
            titleId != bytes32(0) &&
            documentHash != bytes32(0) &&
            cargoId != bytes32(0),
            "Invalid identifier"
        );

        require(
            holder != address(0),
            "Invalid holder"
        );

        require(
            titles[titleId].status == Status.UNREGISTERED,
            "Title already registered"
        );

        require(
            !usedDocumentHashes[documentHash],
            "Document already registered"
        );

        require(
            !usedCargoIds[cargoId],
            "Cargo already registered"
        );

        Title storage title = titles[titleId];

        title.titleId = titleId;
        title.documentHash = documentHash;
        title.cargoId = cargoId;
        title.carrier = msg.sender;
        title.holder = holder;
        title.status = Status.AVAILABLE;
        title.issuedAt = block.timestamp;
        title.updatedAt = block.timestamp;

        usedDocumentHashes[documentHash] = true;
        usedCargoIds[cargoId] = true;

        emit TitleMinted(titleId, msg.sender, holder);
    }

    // 8. Holder authorises a financing bank

    function authorisePledge(
        bytes32 titleId,
        address bank
    ) external {

        Title storage title = titles[titleId];

        require(
            msg.sender == title.holder,
            "Caller is not the title holder"
        );

        require(
            title.status == Status.AVAILABLE,
            "Title is not available"
        );

        require(
            authorisedBanks[bank],
            "Unauthorised bank"
        );

        title.approvedBank = bank;
        title.updatedAt = block.timestamp;

        emit PledgeAuthorised(titleId, bank);
    }

    // 9. Cancel unused financing approval

    function cancelPledgeApproval(
        bytes32 titleId
    ) external {

        Title storage title = titles[titleId];

        require(
            msg.sender == title.holder,
            "Caller is not the title holder"
        );

        require(
            title.status == Status.AVAILABLE,
            "Title is not available"
        );

        title.approvedBank = address(0);
        title.updatedAt = block.timestamp;

        emit PledgeApprovalCancelled(titleId);
    }

    // 10. Register an exclusive financing claim

    function pledgeTitle(
        bytes32 titleId
    ) external {

        require(
            authorisedBanks[msg.sender],
            "Unauthorised bank"
        );

        Title storage title = titles[titleId];

        require(
            title.status == Status.AVAILABLE,
            "Title unavailable or already pledged"
        );

        require(
            title.approvedBank == msg.sender,
            "Bank not approved by title holder"
        );

        title.lender = msg.sender;
        title.status = Status.PLEDGED;
        title.approvedBank = address(0);
        title.updatedAt = block.timestamp;

        emit TitlePledged(titleId, msg.sender);
    }

    // 11. Release financing restriction

    function releaseLien(
        bytes32 titleId
    ) external {

        Title storage title = titles[titleId];

        require(
            title.status == Status.PLEDGED,
            "No active financing claim"
        );

        require(
            msg.sender == title.lender,
            "Only active lender can release lien"
        );

        address previousLender = title.lender;

        title.lender = address(0);
        title.status = Status.AVAILABLE;
        title.approvedBank = address(0);
        title.updatedAt = block.timestamp;

        emit LienReleased(titleId, previousLender);
    }

    // 12. Transfer electronic title control

    function transferTitle(
        bytes32 titleId,
        address newHolder
    ) external {

        Title storage title = titles[titleId];

        require(
            title.status == Status.AVAILABLE,
            "Title cannot be transferred in current state"
        );

        require(
            msg.sender == title.holder,
            "Caller is not the title holder"
        );

        require(
            newHolder != address(0),
            "Invalid new holder"
        );

        require(
            newHolder != title.holder,
            "Holder cannot transfer to itself"
        );

        address previousHolder = title.holder;

        title.holder = newHolder;
        title.approvedBank = address(0);
        title.updatedAt = block.timestamp;

        emit TitleTransferred(
            titleId,
            previousHolder,
            newHolder
        );
    }

    // 13. Request surrender

    function requestSurrender(
        bytes32 titleId
    ) external {

        Title storage title = titles[titleId];

        require(
            msg.sender == title.holder,
            "Caller is not the title holder"
        );

        require(
            title.status == Status.AVAILABLE,
            "Title cannot be surrendered in current state"
        );

        title.status = Status.SURRENDER_PENDING;
        title.approvedBank = address(0);
        title.updatedAt = block.timestamp;

        emit SurrenderRequested(titleId, msg.sender);
    }

    // 14. Accept surrender and permanently retire title

    function acceptSurrender(
        bytes32 titleId
    ) external {

        Title storage title = titles[titleId];

        require(
            authorisedCarriers[msg.sender] &&
            msg.sender == title.carrier,
            "Only issuing carrier can accept surrender"
        );

        require(
            title.status == Status.SURRENDER_PENDING,
            "No pending surrender request"
        );

        title.status = Status.RETIRED;
        title.holder = address(0);
        title.lender = address(0);
        title.approvedBank = address(0);
        title.updatedAt = block.timestamp;

        // Historical identifiers remain registered.
        // Retired titles cannot be issued again.

        emit TitleRetired(titleId);
    }

    // 15. Read-only verification functions

    function getTitle(
        bytes32 titleId
    ) external view returns (Title memory) {

        return titles[titleId];
    }

    function isPledged(
        bytes32 titleId
    ) external view returns (bool) {

        return titles[titleId].status == Status.PLEDGED;
    }

    function verifyDocument(
        bytes32 titleId,
        bytes32 documentHash
    ) external view returns (bool) {

        return (
            titles[titleId].status != Status.UNREGISTERED &&
            titles[titleId].documentHash == documentHash
        );
    }
}
