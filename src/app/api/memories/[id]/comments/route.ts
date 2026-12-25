import { randomUUID } from "node:crypto";
import { requireCouple } from "@/lib/couple";
import { sql } from "@/lib/db";
import { cleanText, fail, handleError, json, readJson } from "@/lib/http";
import { requireUser } from "@/lib/session";

export async function POST(request: Request, context: { params: Promise<{ id: string }> }) {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    const { id } = await context.params;
    const owned = await sql("select id from memories where id = $1 and couple_id = $2", [id, couple.id]);
    if (!owned.length) return fail("Xotira topilmadi", 404);
    const body = await readJson<{ body?: string }>(request);
    const text = cleanText(body.body, 500);
    if (!text) return fail("Izoh yozing");
    const commentId = randomUUID();
    await sql("insert into comments (id, memory_id, author_id, body) values ($1, $2, $3, $4)", [
      commentId,
      id,
      user.id,
      text,
    ]);
    return json({
      comment: {
        id: commentId,
        body: text,
        createdAt: new Date().toISOString(),
        authorName: user.full_name,
      },
    });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
