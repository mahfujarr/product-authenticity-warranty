import assert from "node:assert/strict";
import { describe, it } from "node:test";

import { network } from "hardhat";

describe("ProductRegistry", async function () {
  const { viem } = await network.create();

  it("Should register a product and verify its authenticity", async function () {
    const registry = await viem.deployContract("ProductRegistry");

    await registry.write.registerProduct([
      "SAM-001",
      "Samsung Galaxy S25",
      "Samsung",
      "S25",
    ]);

    const isAuthentic = await registry.read.verifyProduct(["SAM-001"]);

    assert.equal(isAuthentic, true);
  });

  it("Should return the correct product details", async function () {
    const registry = await viem.deployContract("ProductRegistry");

    await registry.write.registerProduct([
      "SAM-002",
      "Samsung Galaxy S25",
      "Samsung",
      "S25",
    ]);

    const details = await registry.read.getProductDetails(["SAM-002"]);

    assert.equal(details[0], "Samsung Galaxy S25");
    assert.equal(details[1], "Samsung");
    assert.equal(details[2], "S25");
    assert.ok(details[3] > 0n);
  });

  it("Should register a warranty and report it as active", async function () {
    const registry = await viem.deployContract("ProductRegistry");

    await registry.write.registerProduct([
      "SAM-003",
      "Samsung Galaxy S25",
      "Samsung",
      "S25",
    ]);

    // Warranty duration: 1 year in seconds
    await registry.write.registerWarranty(["SAM-003", 31536000n]);

    const warranty = await registry.read.checkWarranty(["SAM-003"]);

    assert.equal(warranty[0], true); // Warranty registered
    assert.equal(warranty[1], true); // Warranty active
    assert.ok(warranty[3] > warranty[2]); // Expiry after start
  });

  it("Should report no warranty for a product without a registered warranty", async function () {
    const registry = await viem.deployContract("ProductRegistry");

    await registry.write.registerProduct([
      "SAM-004",
      "Samsung Galaxy S25",
      "Samsung",
      "S25",
    ]);

    const warranty = await registry.read.checkWarranty(["SAM-004"]);

    assert.equal(warranty[0], false);
    assert.equal(warranty[1], false);
    assert.equal(warranty[2], 0n);
    assert.equal(warranty[3], 0n);
  });
});
