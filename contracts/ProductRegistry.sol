// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ProductRegistry {

    struct Product {
        string name;
        string manufacturer;
        bool exists;
    }

    mapping(string => Product) public products;

    function registerProduct(
        string memory _id,
        string memory _name,
        string memory _manufacturer
    ) public {
        require(!products[_id].exists, "Product already registered");

        products[_id] = Product(
            _name,
            _manufacturer,
            true
        );
    }

    function verifyProduct(string memory _id)
        public
        view
        returns (string memory, string memory, bool)
    {
        Product memory product = products[_id];

        return (
            product.name,
            product.manufacturer,
            product.exists
        );
    }
}
