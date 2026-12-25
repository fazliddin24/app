import { sql } from "@/lib/db";
import { cleanText, fail, handleError, isEmail, isUsername, json, readJson } from "@/lib/http";
import { requireUser } from "@/lib/session";

export async function PATCH(request: Request) {
  try {
    const user = await requireUser();
    const body = await readJson<{
      fullName?: string;
      username?: string;
      email?: string;
      theme?: string;
    }>(request);

    if (body.fullName !== undefined) {
      const fullName = cleanText(body.fullName, 80);
      if (fullName.length < 2) return fail("Ismni kiriting");
      await sql("update users set full_name = $1 where id = $2", [fullName, user.id]);
    }
    if (body.username !== undefined) {
      const username = cleanText(body.username, 24).toLowerCase();
      if (!isUsername(username)) return fail("Username 3-24 ta harf, raqam yoki nuqta bo'lishi kerak");
      const clash = await sql("select id from users where username = $1 and id <> $2", [username, user.id]);
      if (clash.length) return fail("Bu username band", 409);
      await sql("update users set username = $1 where id = $2", [username, user.id]);
    }
    if (body.email !== undefined) {
      const email = cleanText(body.email, 120).toLowerCase();
      if (!isEmail(email)) return fail("Email manzilini to'g'ri kiriting");
      const clash = await sql("select id from users where email = $1 and id <> $2", [email, user.id]);
      if (clash.length) return fail("Bu email band", 409);
      await sql("update users set email = $1 where id = $2", [email, user.id]);
    }
    if (body.theme !== undefined) {
      const theme = body.theme === "light" ? "light" : "dark";
      await sql("update users set theme = $1 where id = $2", [theme, user.id]);
    }
    return json({ ok: true });
  } catch (error) {
    return handleError(error);
  }
}
