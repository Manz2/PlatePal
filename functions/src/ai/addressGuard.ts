import { BlockList, isIP, isIPv4, isIPv6 } from "node:net";

export const MAX_URL_LENGTH = 2_000;

/** IPv4-Bereiche, die nicht ins öffentliche Internet führen (IANA Special-Purpose Registry). */
const BLOCKED_V4: [string, number][] = [
  ["0.0.0.0", 8],
  ["10.0.0.0", 8],
  ["100.64.0.0", 10],
  ["127.0.0.0", 8],
  ["169.254.0.0", 16], // link-local, darunter der Metadaten-Dienst
  ["172.16.0.0", 12],
  ["192.0.0.0", 24],
  ["192.0.2.0", 24],
  ["192.88.99.0", 24],
  ["192.168.0.0", 16],
  ["198.18.0.0", 15],
  ["198.51.100.0", 24],
  ["203.0.113.0", 24],
  ["224.0.0.0", 4], // Multicast
  ["240.0.0.0", 4], // reserviert und Broadcast
];

/** Ausnahmen innerhalb von 2000::/3. Alles außerhalb ist ohnehin gesperrt. */
const BLOCKED_V6: [string, number][] = [
  ["2001::", 23], // Protokollzuweisungen, darunter Teredo
  ["2001:db8::", 32],
  ["2002::", 16], // 6to4 enthält eine IPv4-Adresse
  ["3fff::", 20],
];

const blockedV4 = new BlockList();
for (const [net, prefix] of BLOCKED_V4) blockedV4.addSubnet(net, prefix, "ipv4");
const blockedV6 = new BlockList();
for (const [net, prefix] of BLOCKED_V6) blockedV6.addSubnet(net, prefix, "ipv6");
const globalV6 = new BlockList();
globalV6.addSubnet("2000::", 3, "ipv6");

/**
 * Nur Adressen im öffentlichen Internet. IPv6 ist als Positivliste gebaut:
 * Loopback, fc00::/7, fe80::/10, NAT64 und IPv4-mapped (`::ffff:…`) liegen
 * außerhalb von 2000::/3 und sind damit gesperrt.
 */
export function isPublicAddress(address: string): boolean {
  if (isIPv4(address)) return !blockedV4.check(address, "ipv4");
  if (!isIPv6(address) || address.includes("%")) return false;
  return globalV6.check(address, "ipv6") && !blockedV6.check(address, "ipv6");
}

/** Hostname ohne die eckigen Klammern von IPv6-Adressen. */
export function bareHost(url: URL): string {
  return url.hostname.replace(/^\[|\]$/g, "");
}

/**
 * Formale Prüfung ohne Netz: https, Standardport, keine Zugangsdaten. Die
 * URL-Klasse hat Schreibweisen wie `0x7f.1` da schon zu einer IP aufgelöst.
 */
export function parseHttpsUrl(raw: string, base?: URL): URL | null {
  if (raw.length > MAX_URL_LENGTH || !URL.canParse(raw, base?.href)) return null;
  const url = new URL(raw, base?.href);
  if (url.protocol !== "https:" || url.port !== "" || url.username !== "" || url.password !== "") {
    return null;
  }
  url.hash = "";
  return url.href.length > MAX_URL_LENGTH ? null : url;
}

export type LookupAll = (host: string) => Promise<string[]>;

/**
 * Löst den Host auf und liefert die geprüften Adressen. Ist auch nur eine
 * davon intern, gilt der ganze Host als gesperrt.
 */
export async function resolvePublicAddresses(url: URL, lookup: LookupAll): Promise<string[] | null> {
  const host = bareHost(url);
  if (isIP(host) !== 0) return isPublicAddress(host) ? [host] : null;
  if (/(^|\.)(localhost|local|internal|localdomain|home\.arpa)\.?$/i.test(host)) return null;
  const addresses = await lookup(host);
  return addresses.length > 0 && addresses.every(isPublicAddress) ? addresses : null;
}
