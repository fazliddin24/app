import { randomUUID } from "node:crypto";
import { getCoupleForUser } from "@/lib/couple";
import { sql } from "@/lib/db";
import { cleanText, fail, handleError, json, makeCode, readJson } from "@/lib/http";
import { requireUser } from "@/lib/session";

export async function POST(request: Request) {
  try {
    const user = await requireUser();
    if (await getCoupleForUser(user.id)) return fail("Siz allaqachon juftlikdasiz", 409);
    const body = await readJson<{ nameA?: string; nameB?: string; startDate?: string }>(request);
    const nameA = cleanText(body.nameA, 40);
    const nameB = cleanText(body.nameB, 40);
    const startDate = cleanText(body.startDate, 10);
    if (nameA.length < 1 || nameB.length < 1) return fail("Ikkala ismni ham kiriting");
    if (!/^\d{4}-\d{2}-\d{2}$/.test(startDate)) return fail("Birgalikdagi sanani tanlang");
    if (Number.isNaN(Date.parse(startDate))) return fail("Sana noto'g'ri");

    const id = randomUUID();
    let invite = makeCode();
    for (let i = 0; i < 5; i += 1) {
      const clash = await sql("select id from couples where invite_code = $1", [invite]);
      if (!clash.length) break;
      invite = makeCode();
    }
    await sql(
      `insert into couples (id, invite_code, name_a, name_b, start_date, created_by)
       values ($1, $2, $3, $4, $5, $6)`,
      [id, invite, nameA, nameB, startDate, user.id],
    );
    await sql("insert into couple_members (couple_id, user_id) values ($1, $2)", [id, user.id]);
    return json({ ok: true, inviteCode: invite });
  } catch (error) {
    return handleError(error);
  }
}
