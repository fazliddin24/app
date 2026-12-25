import { sql } from "@/lib/db";
import { cleanText, fail, handleError, json, readJson } from "@/lib/http";
import { verifyPassword } from "@/lib/password";
import { createSession } from "@/lib/session";

export async function POST(request: Request) {
  try {
    const body = await readJson<{ login?: string; password?: string }>(request);
    const login = cleanText(body.login, 120).toLowerCase();
    const password = typeof body.password === "string" ? body.password : "";
    if (!login || password.length < 6) return fail("Username yoki email va parolni kiriting");

    const rows = await sql<{ id: string; password_hash: string }>(
      "select id, password_hash from users where username = $1 or email = $1",
      [login],
    );
    const user = rows[0];
    if (!user || !(await verifyPassword(password, user.password_hash))) {
      return fail("Login yoki parol noto'g'ri", 401);
    }
    await createSession(user.id);
    return json({ ok: true });
  } catch (error) {
    return handleError(error);
  }
}
