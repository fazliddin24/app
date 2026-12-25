import { randomUUID } from "node:crypto";
import { sql } from "./db";

const IMAGE_TYPES = new Set(["image/jpeg", "image/png", "image/webp", "image/gif"]);
const VIDEO_TYPES = new Set(["video/mp4", "video/webm", "video/quicktime"]);
const MAX_IMAGE = 8 * 1024 * 1024;
const MAX_VIDEO = 24 * 1024 * 1024;

export type StoredMedia = {
  id: string;
  mime: string;
  kind: "image" | "video";
};

export async function saveUpload(
  file: File,
  ownerId: string,
  coupleId: string | null,
): Promise<StoredMedia> {
  const mime = file.type || "application/octet-stream";
  const isImage = IMAGE_TYPES.has(mime);
  const isVideo = VIDEO_TYPES.has(mime);
  if (!isImage && !isVideo) {
    throw Object.assign(new Error("Faqat rasm yoki video yuklash mumkin"), { status: 400 });
  }
  const max = isImage ? MAX_IMAGE : MAX_VIDEO;
  if (file.size <= 0 || file.size > max) {
    throw Object.assign(new Error(isImage ? "Rasm 8 MB dan kichik bo'lishi kerak" : "Video 24 MB dan kichik bo'lishi kerak"), {
      status: 400,
    });
  }
  const bytes = Buffer.from(await file.arrayBuffer());
  const id = randomUUID();
  const kind = isImage ? "image" : "video";
  await sql(
    "insert into media (id, owner_id, couple_id, mime, kind, bytes) values ($1, $2, $3, $4, $5, $6)",
    [id, ownerId, coupleId, mime, kind, bytes],
  );
  return { id, mime, kind };
}

export function asBuffer(value: unknown): Buffer {
  if (Buffer.isBuffer(value)) return value;
  if (value instanceof Uint8Array) return Buffer.from(value);
  if (typeof value === "string") return Buffer.from(value, "binary");
  throw new Error("Media o'qilmadi");
}
