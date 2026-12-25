import { requireCouple } from "@/lib/couple";
import { sql } from "@/lib/db";
import { fail, handleError, json } from "@/lib/http";
import { saveUpload } from "@/lib/media";
import { getRoomByCode } from "@/lib/rooms";
import { requireUser } from "@/lib/session";

export async function POST(request: Request, context: { params: Promise<{ code: string }> }) {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    const { code } = await context.params;
    const room = await getRoomByCode(code.toUpperCase());
    if (!room || room.couple_id !== couple.id) return fail("Xona topilmadi", 404);
    const form = await request.formData();
    const file = form.get("file");
    if (!(file instanceof File)) return fail("Video tanlang");
    if (!file.type.startsWith("video/")) return fail("Faqat video yuklash mumkin");
    const media = await saveUpload(file, user.id, couple.id);
    await sql(
      "update rooms set video_media_id = $1, video_url = null, playing = false, playback_seconds = 0, playback_updated_at = now() where id = $2",
      [media.id, room.id],
    );
    return json({ videoMediaId: media.id });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
