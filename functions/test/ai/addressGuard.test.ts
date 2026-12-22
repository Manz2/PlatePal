import { describe, expect, it, vi } from "vitest";

import { isPublicAddress, parseHttpsUrl, resolvePublicAddresses, type LookupAll } from "../../src/ai/addressGuard";

const PUBLIC = ["93.184.216.34", "8.8.8.8", "172.15.0.1", "172.32.0.1", "100.63.0.1", "100.128.0.1", "2606:4700::1111", "2a00:1450:4001:80b::200e"];
const INTERNAL = [
  "0.0.0.0", "10.0.0.1", "10.255.255.255", "100.64.0.1", "127.0.0.1", "127.255.0.1", "169.254.169.254",
  "172.16.0.1", "172.31.255.255", "192.0.0.1", "192.0.2.1", "192.168.1.1", "198.18.0.1", "198.51.100.1",
  "203.0.113.1", "224.0.0.1", "240.0.0.1", "255.255.255.255",
  "::", "::1", "fe80::1", "fe80::1%eth0", "fc00::1", "fd00:ec2::254", "fd20:ce::254", "ff02::1", "2001:db8::1", "2001::1",
  "3fff::1", "2002:7f00:1::", "64:ff9b::7f00:1", "64:ff9b::a9fe:a9fe", "::7f00:1",
  "::ffff:127.0.0.1", "::ffff:7f00:1", "::ffff:169.254.169.254", "::ffff:a9fe:a9fe", "::ffff:10.0.0.1", "0:0:0:0:0:ffff:c0a8:0101",
];

describe("isPublicAddress", () => {
  it.each(PUBLIC)("erlaubt %s", (address) => { expect(isPublicAddress(address)).toBe(true); });
  it.each(INTERNAL)("sperrt %s", (address) => { expect(isPublicAddress(address)).toBe(false); });
  it.each(["", "example.com", "127.1", "0177.0.0.1", "1.2.3.4.5"])("sperrt Unlesbares: %j", (address) => {
    expect(isPublicAddress(address)).toBe(false);
  });
});

describe("parseHttpsUrl", () => {
  it.each([
    ["https://example.com/a?b=1#teil", "https://example.com/a?b=1"],
    ["https://example.com:443/", "https://example.com/"],
    ["https://käse.example/", "https://xn--kse-qla.example/"],
  ])("nimmt %s", (raw, href) => { expect(parseHttpsUrl(raw)?.href).toBe(href); });

  it.each([
    "http://example.com/", "ftp://example.com/", "file:///etc/passwd", "gopher://example.com/", "data:text/html,x",
    "javascript:alert(1)", "https://example.com:8443/", "https://example.com:80/", "https://user:pass@example.com/",
    "https://user@example.com/", "https://", "example.com", "", "//example.com", `https://example.com/${"a".repeat(2_000)}`,
    `https://example.com/${"ä".repeat(1_000)}`,
  ])("weist %s ab", (raw) => { expect(parseHttpsUrl(raw)).toBeNull(); });
});

describe("resolvePublicAddresses", () => {
  const check = (raw: string, lookup: LookupAll) => {
    const url = parseHttpsUrl(raw);
    if (url === null) throw new Error("URL");
    return resolvePublicAddresses(url, lookup);
  };

  it("liefert geprüfte Adressen", async () => {
    await expect(check("https://example.com", () => Promise.resolve(["8.8.8.8", "2606:4700::1111"]))).resolves.toEqual(["8.8.8.8", "2606:4700::1111"]);
  });

  it("sperrt den Host, sobald eine einzige Adresse intern ist oder keine da ist", async () => {
    await expect(check("https://example.com", () => Promise.resolve(["8.8.8.8", "10.0.0.1"]))).resolves.toBeNull();
    await expect(check("https://example.com", () => Promise.resolve(["::ffff:127.0.0.1"]))).resolves.toBeNull();
    await expect(check("https://example.com", () => Promise.resolve([]))).resolves.toBeNull();
  });

  it.each([
    "https://127.0.0.1/", "https://127.1/", "https://2130706433/", "https://0x7f000001/", "https://0177.0.0.1/", "https://0/",
    "https://169.254.169.254/latest", "https://[::1]/", "https://[::ffff:127.0.0.1]/", "https://[fd00:ec2::254]/",
    "https://①②⑦.0.0.1/", "https://localhost/", "https://LOCALHOST./", "https://a.localhost/", "https://metadata.google.internal/",
    "https://metadata.google.internal./", "https://drucker.local/", "https://router.home.arpa/",
  ])("sperrt %s ohne DNS-Anfrage", async (raw) => {
    const lookup = vi.fn<LookupAll>().mockResolvedValue(["8.8.8.8"]);
    await expect(check(raw, lookup)).resolves.toBeNull();
    expect(lookup).not.toHaveBeenCalled();
  });
});
