import { describe, expect, it } from "vitest";

import { DAILY_LIMIT, resolveDailyLimit, usageDayKey } from "../../src/ai/usage";

describe("resolveDailyLimit", () => {
  it("nutzt AI_DAILY_LIMIT, sonst den Standard", () => {
    expect(resolveDailyLimit({})).toBe(DAILY_LIMIT);
    expect(resolveDailyLimit({ AI_DAILY_LIMIT: " 100 " })).toBe(100);
  });

  it.each(["viel", "-5", "0", "1.5", "1e9999", ""])("übergeht den ungültigen Wert %j", (value) => {
    expect(resolveDailyLimit({ AI_DAILY_LIMIT: value })).toBe(DAILY_LIMIT);
  });
});

describe("usageDayKey", () => {
  it("rechnet in Berliner Zeit, auch in der Sommerzeit", () => {
    expect(usageDayKey(new Date("2026-12-06T22:59:59Z"))).toBe("2026-12-06");
    expect(usageDayKey(new Date("2026-12-06T23:00:00Z"))).toBe("2026-12-07");
    expect(usageDayKey(new Date("2026-07-06T22:00:00Z"))).toBe("2026-07-07");
  });
});
