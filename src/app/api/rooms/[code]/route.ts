import { requireCouple } from "@/lib/couple";
import { sql } from "@/lib/db";
import { fail, handleError, isSafeHttpUrl, json, readJson } from "@/lib/http";
import { getRoomByCode, roomSnapshot } from "@/lib/rooms";
import { requireUser } from "@/lib/session";

async function loadOwnedRoom(userId: string, code: string) {
  const couple = await requireCouple(userId);
  const room = await getRoomByCode(code.toUpperCase());
  if (!room || room.couple_id !== couple.id) return null;
  return room;
}

export async function GET(_request: Request, context: { params: Promise<{ code: string }> }) {
  try {
    const user = await requireUser();
    const { code } = await context.params;
    const room = await loadOwnedRoom(user.id, code);
    if (!room) return fail("Xona topilmadi", 404);
    return json(await roomSnapshot(room, user.id));
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}

export async function PATCH(request: Request, context: { params: Promise<{ code: string }> }) {
  try {
    const user = await requireUser();
    const { code } = await context.params;
    const room = await loadOwnedRoom(user.id, code);
    if (!room) return fail("Xona topilmadi", 404);
    const body = await readJson<{
      videoUrl?: string | null;
      playing?: boolean;
      currentTime?: number;
    }>(request);

    if (body.videoUrl !== undefined) {
      if (body.videoUrl === null || body.videoUrl === "") {
        await sql(
          "update rooms set video_url = null, video_media_id = null, playing = false, playback_seconds = 0, playback_updated_at = now() where id = $1",
          [room.id],
        );
      } else if (!isSafeHttpUrl(body.videoUrl)) {
        return fail("Video havolasi http yoki https bo'lishi kerak");
      } else {
        await sql(
          "update rooms set video_url = $1, video_media_id = null, playing = false, playback_seconds = 0, playback_updated_at = now() where id = $2",
          [body.videoUrl, room.id],
        );
      }
    }

    if (typeof body.playing === "boolean" || typeof body.currentTime === "number") {
      const playing = typeof body.playing === "boolean" ? body.playing : room.playing;
      const currentTime =
        typeof body.currentTime === "number" && Number.isFinite(body.currentTime)
          ? Math.max(0, body.currentTime)
          : Number(room.playback_seconds);
      await sql(
        "update rooms set playing = $1, playback_seconds = $2, playback_updated_at = now() where id = $3",
        [playing, currentTime, room.id],
      );
    }

    const fresh = await getRoomByCode(room.code);
    if (!fresh) return fail("Xona topilmadi", 404);
    return json(await roomSnapshot(fresh, user.id));
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
