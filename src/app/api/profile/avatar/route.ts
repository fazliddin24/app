import { sql } from "@/lib/db";
import { fail, handleError, json } from "@/lib/http";
import { saveUpload } from "@/lib/media";
import { requireUser } from "@/lib/session";
import { getCoupleForUser } from "@/lib/couple";

export async function POST(request: Request) {
  try {
    const user = await requireUser();
    const couple = await getCoupleForUser(user.id);
    const form = await request.formData();
    const file = form.get("file");
    if (!(file instanceof File)) return fail("Surat tanlang");
    if (!file.type.startsWith("image/")) return fail("Faqat rasm yuklash mumkin");
    const media = await saveUpload(file, user.id, couple?.id ?? null);
    await sql("update users set avatar_media_id = $1 where id = $2", [media.id, user.id]);
    return json({ avatarMediaId: media.id });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
