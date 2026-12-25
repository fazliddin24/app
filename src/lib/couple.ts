import { sql } from "./db";

export type CoupleRow = {
  id: string;
  invite_code: string;
  name_a: string;
  name_b: string;
  start_date: string;
  photo_media_id: string | null;
  created_by: string;
};

export async function getCoupleForUser(userId: string): Promise<CoupleRow | null> {
  const rows = await sql<CoupleRow>(
    `select c.id, c.invite_code, c.name_a, c.name_b, c.start_date::text as start_date,
            c.photo_media_id, c.created_by
     from couple_members m
     join couples c on c.id = m.couple_id
     where m.user_id = $1`,
    [userId],
  );
  return rows[0] ?? null;
}

export async function requireCouple(userId: string): Promise<CoupleRow> {
  const couple = await getCoupleForUser(userId);
  if (!couple) {
    const error = new Error("Avval juftlikni sozlang");
    (error as Error & { status?: number }).status = 409;
    throw error;
  }
  return couple;
}

export async function coupleMemberCount(coupleId: string): Promise<number> {
  const rows = await sql<{ count: string }>(
    "select count(*)::text as count from couple_members where couple_id = $1",
    [coupleId],
  );
  return Number(rows[0]?.count ?? 0);
}

export async function userInCouple(userId: string, coupleId: string): Promise<boolean> {
  const rows = await sql<{ user_id: string }>(
    "select user_id from couple_members where user_id = $1 and couple_id = $2",
    [userId, coupleId],
  );
  return rows.length > 0;
}
