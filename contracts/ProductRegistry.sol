// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ProductRegistry {

    // Product information
    struct Product {
        string name;
        string manufacturer;
        string model;
        uint256 registrationTime;
        bool exists;
    }

    // Warranty information
    struct Warranty {
        uint256 startTime;
        uint256 duration;
        bool registered;
    }

    // Administrator address
    address public admin;

    // Product and warranty records
    mapping(string => Product) public products;
    mapping(string => Warranty) public warranties;

    // Events
    event ProductRegistered(
        string productId,
        string name,
        string manufacturer
    );

    event WarrantyRegistered(
        string productId,
        uint256 startTime,
        uint256 duration
    );

    // Restrict certain functions to the administrator
    modifier onlyAdmin() {
        require(msg.sender == admin, "Not authorized");
        _;
    }

    // Set contract deployer as administrator
    constructor() {
        admin = msg.sender;
    }

    // Register a new product
    function registerProduct(
        string memory _id,
        string memory _name,
        string memory _manufacturer,
        string memory _model
    ) public onlyAdmin {

        require(!products[_id].exists, "Product already registered");

        products[_id] = Product({
            name: _name,
            manufacturer: _manufacturer,
            model: _model,
            registrationTime: block.timestamp,
            exists: true
        });

        emit ProductRegistered(
            _id,
            _name,
            _manufacturer
        );
    }

    // Register warranty for an existing product
    function registerWarranty(
        string memory _id,
        uint256 _duration
    ) public onlyAdmin {

        require(products[_id].exists, "Product does not exist");
        require(!warranties[_id].registered, "Warranty already registered");
        require(_duration > 0, "Invalid warranty duration");

        warranties[_id] = Warranty({
            startTime: block.timestamp,
            duration: _duration,
            registered: true
        });

        emit WarrantyRegistered(
            _id,
            block.timestamp,
            _duration
        );
    }

    // Verify product authenticity
    function verifyProduct(
        string memory _id
    ) public view returns (bool) {

        return products[_id].exists;
    }

    // Retrieve product information
    function getProductDetails(
        string memory _id
    )
        public
        view
        returns (
            string memory,
            string memory,
            string memory,
            uint256
        )
    {
        require(products[_id].exists, "Product does not exist");

        Product memory product = products[_id];

        return (
            product.name,
            product.manufacturer,
            product.model,
            product.registrationTime
        );
    }

    // Check warranty validity
    function checkWarranty(
        string memory _id
    )
        public
        view
        returns (
            bool,
            bool,
            uint256,
            uint256
        )
    {
        require(products[_id].exists, "Product does not exist");

        Warranty memory warranty = warranties[_id];

        if (!warranty.registered) {
            return (false, false, 0, 0);
        }

        uint256 expiryTime = warranty.startTime + warranty.duration;

        bool active = block.timestamp < expiryTime;

        return (
            true,
            active,
            warranty.startTime,
            expiryTime
        );
    }

}
