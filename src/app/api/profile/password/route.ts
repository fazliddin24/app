import { sql } from "@/lib/db";
import { fail, handleError, json, readJson } from "@/lib/http";
import { hashPassword, verifyPassword } from "@/lib/password";
import { requireUser } from "@/lib/session";

export async function POST(request: Request) {
  try {
    const user = await requireUser();
    const body = await readJson<{ current?: string; next?: string; repeat?: string }>(request);
    const current = typeof body.current === "string" ? body.current : "";
    const next = typeof body.next === "string" ? body.next : "";
    const repeat = typeof body.repeat === "string" ? body.repeat : "";
    if (next.length < 6) return fail("Yangi parol kamida 6 ta belgidan iborat bo'lsin");
    if (next !== repeat) return fail("Yangi parollar mos kelmadi");
    const rows = await sql<{ password_hash: string }>("select password_hash from users where id = $1", [user.id]);
    if (!rows[0] || !(await verifyPassword(current, rows[0].password_hash))) {
      return fail("Joriy parol noto'g'ri", 401);
    }
    await sql("update users set password_hash = $1 where id = $2", [await hashPassword(next), user.id]);
    return json({ ok: true });
  } catch (error) {
    return handleError(error);
  }
}
