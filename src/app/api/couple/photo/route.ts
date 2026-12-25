import { requireCouple } from "@/lib/couple";
import { sql } from "@/lib/db";
import { fail, handleError, json } from "@/lib/http";
import { saveUpload } from "@/lib/media";
import { requireUser } from "@/lib/session";

export async function POST(request: Request) {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    const form = await request.formData();
    const file = form.get("file");
    if (!(file instanceof File)) return fail("Surat tanlang");
    if (!file.type.startsWith("image/")) return fail("Faqat rasm yuklash mumkin");
    const media = await saveUpload(file, user.id, couple.id);
    await sql("update couples set photo_media_id = $1 where id = $2", [media.id, couple.id]);
    return json({ photoMediaId: media.id });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}

export async function DELETE() {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    await sql("update couples set photo_media_id = null where id = $1", [couple.id]);
    return json({ ok: true });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
