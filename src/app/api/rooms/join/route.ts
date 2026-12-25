import { requireCouple } from "@/lib/couple";
import { cleanText, fail, handleError, json, readJson } from "@/lib/http";
import { getRoomByCode, touchMember } from "@/lib/rooms";
import { requireUser } from "@/lib/session";

export async function POST(request: Request) {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    const body = await readJson<{ code?: string }>(request);
    const code = cleanText(body.code, 12).toUpperCase();
    if (code.length < 4) return fail("Xona kodini kiriting");
    const room = await getRoomByCode(code);
    if (!room || room.couple_id !== couple.id) return fail("Xona topilmadi", 404);
    await touchMember(room.id, user.id);
    return json({ code: room.code });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
