import sharp from "sharp";
import { describe, expect, it } from "vitest";
import { imageId, resizeJpeg } from "../../scripts/image-copy";

const create = (width: number, height: number) =>
  sharp({ create: { width, height, channels: 4, background: { r: 0, g: 0, b: 0, alpha: 0 } } });

describe("Bilder", () => {
  it("verkleinert auf die Kantenlänge, dreht nach EXIF und entfernt Metadaten", async () => {
    const source = await create(2000, 1000).jpeg().withMetadata({ orientation: 6 }).toBuffer();
    const metadata = await sharp(await resizeJpeg(source, 1600)).metadata();
    expect(metadata).toMatchObject({ format: "jpeg", width: 800, height: 1600 });
    expect(metadata.orientation).toBeUndefined();
    expect(metadata.exif).toBeUndefined();
  });

  it("vergrößert nicht und legt Durchsichtiges auf Weiß", async () => {
    const output = await resizeJpeg(await create(20, 10).png().toBuffer(), 400);
    const { data, info } = await sharp(output).raw().toBuffer({ resolveWithObject: true });
    expect([info.width, info.height, data[0]]).toEqual([20, 10, 255]);
  });

  it("wirft bei Dateien, die kein Bild sind", async () => {
    await expect(resizeJpeg(Buffer.from("kein Bild"), 400)).rejects.toThrow();
  });

  it("trennt Titelbild und Anhang derselben Datei", () => {
    expect(imageId("cover", "images/a.jpg")).not.toBe(imageId("attachment", "images/a.jpg"));
  });
});
