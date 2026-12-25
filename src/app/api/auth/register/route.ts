import { randomUUID } from "node:crypto";
import { sql } from "@/lib/db";
import { cleanText, fail, handleError, isEmail, isUsername, json, readJson } from "@/lib/http";
import { hashPassword } from "@/lib/password";
import { createSession } from "@/lib/session";

export async function POST(request: Request) {
  try {
    const body = await readJson<{
      fullName?: string;
      username?: string;
      email?: string;
      password?: string;
    }>(request);
    const fullName = cleanText(body.fullName, 80);
    const username = cleanText(body.username, 24).toLowerCase();
    const email = cleanText(body.email, 120).toLowerCase();
    const password = typeof body.password === "string" ? body.password : "";
    if (fullName.length < 2) return fail("To'liq ismingizni kiriting");
    if (!isUsername(username)) return fail("Username 3-24 ta harf, raqam yoki nuqta bo'lishi kerak");
    if (!isEmail(email)) return fail("Email manzilini to'g'ri kiriting");
    if (password.length < 6) return fail("Parol kamida 6 ta belgidan iborat bo'lsin");

    const existing = await sql<{ id: string }>(
      "select id from users where username = $1 or email = $2",
      [username, email],
    );
    if (existing.length) return fail("Bu username yoki email allaqachon band", 409);

    const id = randomUUID();
    await sql(
      "insert into users (id, full_name, username, email, password_hash) values ($1, $2, $3, $4, $5)",
      [id, fullName, username, email, await hashPassword(password)],
    );
    await createSession(id);
    return json({ ok: true });
  } catch (error) {
    return handleError(error);
  }
}
