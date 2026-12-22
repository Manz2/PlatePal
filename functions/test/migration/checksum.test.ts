import { Timestamp } from "firebase-admin/firestore";
import { describe, expect, it } from "vitest";
import { checksum, targetState } from "../../scripts/checksum";

describe("Prüfsumme", () => {
  const written = { title: "a", createdAt: new Date(5), list: [{ x: 1, y: null }] };
  const read = { list: [{ y: null, x: 1 }], createdAt: Timestamp.fromMillis(5), title: "a" };

  it("hängt nicht an Feldreihenfolge und Datumstyp", () => {
    expect(checksum(read)).toBe(checksum(written));
    expect(checksum({ ...read, title: "b" })).not.toBe(checksum(written));
  });

  it("gibt nur Neues und Unverändertes zum Schreiben frei", () => {
    const known = checksum(written);
    expect(targetState(undefined, undefined)).toBe("open");
    expect(targetState(read, known)).toBe("open");
    expect(targetState({ ...read, title: "b" }, known)).toBe("keptChanged");
    expect(targetState(undefined, known)).toBe("keptDeleted");
    expect(targetState(read, undefined)).toBe("conflict");
  });
});
