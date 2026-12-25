import { getCoupleForUser } from "@/lib/couple";
import { sql } from "@/lib/db";
import { fail, handleError } from "@/lib/http";
import { asBuffer } from "@/lib/media";
import { requireUser } from "@/lib/session";

export async function GET(_request: Request, context: { params: Promise<{ id: string }> }) {
  try {
    const user = await requireUser();
    const { id } = await context.params;
    const rows = await sql<{
      mime: string;
      bytes: unknown;
      owner_id: string;
      couple_id: string | null;
    }>("select mime, bytes, owner_id, couple_id from media where id = $1", [id]);
    const media = rows[0];
    if (!media) return fail("Fayl topilmadi", 404);
    const couple = await getCoupleForUser(user.id);
    const allowed =
      media.owner_id === user.id || (couple !== null && media.couple_id === couple.id);
    if (!allowed) return fail("Ruxsat yo'q", 403);
    const bytes = asBuffer(media.bytes);
    return new Response(new Uint8Array(bytes), {
      headers: {
        "content-type": media.mime,
        "cache-control": "private, max-age=3600",
        "content-length": String(bytes.length),
      },
    });
  } catch (error) {
    return handleError(error);
  }
}
