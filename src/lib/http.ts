import { AuthError } from "./session";

export function json(data: unknown, status = 200): Response {
  return Response.json(data, {
    status,
    headers: { "cache-control": "private, no-store" },
  });
}

export function fail(message: string, status = 400): Response {
  return json({ error: message }, status);
}

export async function readJson<T>(request: Request): Promise<T> {
  try {
    return (await request.json()) as T;
  } catch {
    throw new Error("Noto'g'ri so'rov");
  }
}

export function handleError(error: unknown): Response {
  if (error instanceof AuthError) return fail(error.message, 401);
  const message = error instanceof Error ? error.message : "Xatolik yuz berdi";
  if (message === "Noto'g'ri so'rov") return fail(message, 400);
  console.error(error);
  return fail("Serverda xatolik yuz berdi", 500);
}

export function cleanText(value: unknown, max: number): string {
  if (typeof value !== "string") return "";
  return value.trim().slice(0, max);
}

export function isEmail(value: string): boolean {
  return /^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(value);
}

export function isUsername(value: string): boolean {
  return /^[a-zA-Z0-9._]{3,24}$/.test(value);
}

const CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

export function makeCode(length = 6): string {
  const bytes = crypto.getRandomValues(new Uint8Array(length));
  return Array.from(bytes, (b) => CODE_ALPHABET[b % CODE_ALPHABET.length]).join("");
}

export function isSafeHttpUrl(value: string): boolean {
  try {
    const url = new URL(value);
    return url.protocol === "https:" || url.protocol === "http:";
  } catch {
    return false;
  }
}
