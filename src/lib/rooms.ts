import { sql } from "./db";

export type RoomRow = {
  id: string;
  couple_id: string;
  code: string;
  created_by: string;
  video_url: string | null;
  video_media_id: string | null;
  playing: boolean;
  playback_seconds: number;
  playback_updated_at: string;
};

export async function getRoomByCode(code: string): Promise<RoomRow | null> {
  const rows = await sql<RoomRow>(
    `select id, couple_id, code, created_by, video_url, video_media_id, playing,
            playback_seconds, playback_updated_at::text as playback_updated_at
     from rooms where code = $1`,
    [code],
  );
  return rows[0] ?? null;
}

export async function touchMember(roomId: string, userId: string): Promise<void> {
  await sql(
    `insert into room_members (room_id, user_id, last_seen)
     values ($1, $2, now())
     on conflict (room_id, user_id) do update set last_seen = now()`,
    [roomId, userId],
  );
}

export async function roomSnapshot(room: RoomRow, userId: string) {
  await touchMember(room.id, userId);
  const members = await sql<{ user_id: string; full_name: string; last_seen: string }>(
    `select m.user_id, u.full_name, m.last_seen::text as last_seen
     from room_members m
     join users u on u.id = m.user_id
     where m.room_id = $1`,
    [room.id],
  );
  const messages = await sql<{
    id: string;
    body: string;
    created_at: string;
    author_name: string;
    author_id: string;
  }>(
    `select msg.id, msg.body, msg.created_at::text as created_at, u.full_name as author_name, msg.author_id
     from room_messages msg
     join users u on u.id = msg.author_id
     where msg.room_id = $1
     order by msg.created_at asc
     limit 200`,
    [room.id],
  );
  const now = Date.now();
  const partner = members.find((m) => m.user_id !== userId);
  const partnerOnline = partner ? now - new Date(partner.last_seen).getTime() < 8000 : false;
  return {
    code: room.code,
    videoUrl: room.video_url,
    videoMediaId: room.video_media_id,
    playing: room.playing,
    currentTime: Number(room.playback_seconds),
    playbackUpdatedAt: room.playback_updated_at,
    partnerName: partner?.full_name ?? null,
    partnerOnline,
    waiting: !partnerOnline,
    messages: messages.map((m) => ({
      id: m.id,
      body: m.body,
      createdAt: m.created_at,
      authorName: m.author_name,
      mine: m.author_id === userId,
    })),
  };
}
