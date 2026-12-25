import { randomUUID } from "node:crypto";
import { requireCouple } from "@/lib/couple";
import { sql } from "@/lib/db";
import { cleanText, fail, handleError, json, readJson } from "@/lib/http";
import { getRoomByCode } from "@/lib/rooms";
import { requireUser } from "@/lib/session";

export async function POST(request: Request, context: { params: Promise<{ code: string }> }) {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    const { code } = await context.params;
    const room = await getRoomByCode(code.toUpperCase());
    if (!room || room.couple_id !== couple.id) return fail("Xona topilmadi", 404);
    const body = await readJson<{ body?: string }>(request);
    const text = cleanText(body.body, 500);
    if (!text) return fail("Xabar yozing");
    const id = randomUUID();
    await sql("insert into room_messages (id, room_id, author_id, body) values ($1, $2, $3, $4)", [
      id,
      room.id,
      user.id,
      text,
    ]);
    return json({
      message: {
        id,
        body: text,
        createdAt: new Date().toISOString(),
        authorName: user.full_name,
        mine: true,
      },
    });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
