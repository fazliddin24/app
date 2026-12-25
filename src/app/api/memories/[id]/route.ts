import { requireCouple } from "@/lib/couple";
import { sql } from "@/lib/db";
import { fail, handleError, json } from "@/lib/http";
import { requireUser } from "@/lib/session";

export async function GET(_request: Request, context: { params: Promise<{ id: string }> }) {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    const { id } = await context.params;
    const memories = await sql<{
      id: string;
      title: string;
      media_id: string;
      kind: string;
      created_at: string;
      author_name: string;
    }>(
      `select m.id, m.title, m.media_id, md.kind, m.created_at::text as created_at, u.full_name as author_name
       from memories m
       join media md on md.id = m.media_id
       join users u on u.id = m.author_id
       where m.id = $1 and m.couple_id = $2`,
      [id, couple.id],
    );
    const memory = memories[0];
    if (!memory) return fail("Xotira topilmadi", 404);
    const comments = await sql<{
      id: string;
      body: string;
      created_at: string;
      author_name: string;
    }>(
      `select c.id, c.body, c.created_at::text as created_at, u.full_name as author_name
       from comments c
       join users u on u.id = c.author_id
       where c.memory_id = $1
       order by c.created_at asc`,
      [id],
    );
    return json({
      memory: {
        id: memory.id,
        title: memory.title,
        mediaId: memory.media_id,
        kind: memory.kind,
        createdAt: memory.created_at,
        authorName: memory.author_name,
      },
      comments: comments.map((c) => ({
        id: c.id,
        body: c.body,
        createdAt: c.created_at,
        authorName: c.author_name,
      })),
    });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
