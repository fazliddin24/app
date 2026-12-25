import { coupleMemberCount, getCoupleForUser } from "@/lib/couple";
import { sql } from "@/lib/db";
import { cleanText, fail, handleError, json, readJson } from "@/lib/http";
import { requireUser } from "@/lib/session";

export async function POST(request: Request) {
  try {
    const user = await requireUser();
    if (await getCoupleForUser(user.id)) return fail("Siz allaqachon juftlikdasiz", 409);
    const body = await readJson<{ inviteCode?: string }>(request);
    const inviteCode = cleanText(body.inviteCode, 12).toUpperCase();
    if (inviteCode.length < 4) return fail("Taklif kodini kiriting");
    const rows = await sql<{ id: string }>("select id from couples where invite_code = $1", [inviteCode]);
    const couple = rows[0];
    if (!couple) return fail("Bunday taklif kodi topilmadi", 404);
    if ((await coupleMemberCount(couple.id)) >= 2) return fail("Bu juftlik allaqachon to'liq", 409);
    await sql("insert into couple_members (couple_id, user_id) values ($1, $2)", [couple.id, user.id]);
    return json({ ok: true });
  } catch (error) {
    return handleError(error);
  }
}
