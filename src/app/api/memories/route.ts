import { randomUUID } from "node:crypto";
import { requireCouple } from "@/lib/couple";
import { sql } from "@/lib/db";
import { cleanText, fail, handleError, json } from "@/lib/http";
import { saveUpload } from "@/lib/media";
import { requireUser } from "@/lib/session";

export async function GET() {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    const rows = await sql<{
      id: string;
      title: string;
      media_id: string;
      kind: string;
      created_at: string;
      author_name: string;
      comment_count: string;
    }>(
      `select m.id, m.title, m.media_id, md.kind, m.created_at::text as created_at,
              u.full_name as author_name,
              (select count(*)::text from comments c where c.memory_id = m.id) as comment_count
       from memories m
       join media md on md.id = m.media_id
       join users u on u.id = m.author_id
       where m.couple_id = $1
       order by m.created_at desc`,
      [couple.id],
    );
    return json({
      memories: rows.map((row) => ({
        id: row.id,
        title: row.title,
        mediaId: row.media_id,
        kind: row.kind,
        createdAt: row.created_at,
        authorName: row.author_name,
        commentCount: Number(row.comment_count),
      })),
    });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}

export async function POST(request: Request) {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    const form = await request.formData();
    const file = form.get("file");
    const title = cleanText(form.get("title"), 80) || "Yangi xotira";
    if (!(file instanceof File)) return fail("Rasm yoki video tanlang");
    const media = await saveUpload(file, user.id, couple.id);
    const id = randomUUID();
    await sql(
      "insert into memories (id, couple_id, author_id, title, media_id) values ($1, $2, $3, $4, $5)",
      [id, couple.id, user.id, title, media.id],
    );
    return json({ id });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
