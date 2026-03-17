import { buildModule } from "@nomicfoundation/hardhat-ignition/modules";

export default buildModule("ProxyModule", (m) => {
  const proxy = m.contract("Proxy");

  return { proxy };
});
