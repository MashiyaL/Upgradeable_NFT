const hre = require("hardhat");
const { ethers,upgrades  } = hre;

async function main() {
  const [deployer] = await ethers.getSigners();
  console.log("Deploying with:", deployer.address);

  const Contract = await ethers.getContractFactory("unlockGate");

  const nft = await upgrades.deployProxy(Contract, [
    "ipfs://bafybeifed2hepvl4irbwu47sd4hvown6ptie3uut6fegtywiwqwpygczkq/",
    2,
    "2000000000000000",
    deployer.address
  ], { kind: "uups" });

  await nft.waitForDeployment();
  console.log("Proxy deployed to:", await nft.getAddress());
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});