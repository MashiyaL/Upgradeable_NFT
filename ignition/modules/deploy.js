const { buildModule } = require("@nomicfoundation/hardhat-ignition/modules");

module.exports = buildModule("UUPS_GATE", (m) => {
  const baseURI = "ipfs://bafybeifed2hepvl4irbwu47sd4hvown6ptie3uut6fegtywiwqwpygczkq/";

  const nft = m.contract("unlockGate", [baseURI]);

  return { nft };
});