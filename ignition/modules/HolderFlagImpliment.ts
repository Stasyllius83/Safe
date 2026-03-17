import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("HolderFlagImplimentModule", (m) => {
  const holderFlagImpliment = m.contract("HolderFlagImpliment");

  return { holderFlagImpliment };
});
