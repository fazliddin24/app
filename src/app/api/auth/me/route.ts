import { coupleMemberCount, getCoupleForUser } from "@/lib/couple";
import { sql } from "@/lib/db";
import { handleError, json } from "@/lib/http";
import { getSessionUser } from "@/lib/session";

export async function GET() {
  try {
    const user = await getSessionUser();
    if (!user) return json({ user: null, couple: null });
    const couple = await getCoupleForUser(user.id);
    const members = couple ? await coupleMemberCount(couple.id) : 0;
    const people = couple
      ? await sql<{ id: string; full_name: string; avatar_media_id: string | null }>(
          `select u.id, u.full_name, u.avatar_media_id
           from couple_members m
           join users u on u.id = m.user_id
           where m.couple_id = $1
           order by m.joined_at asc`,
          [couple.id],
        )
      : [];
    return json({
      user: {
        id: user.id,
        fullName: user.full_name,
        username: user.username,
        email: user.email,
        avatarMediaId: user.avatar_media_id,
        theme: user.theme === "light" ? "light" : "dark",
      },
      couple: couple
        ? {
            id: couple.id,
            inviteCode: couple.invite_code,
            nameA: couple.name_a,
            nameB: couple.name_b,
            startDate: couple.start_date,
            photoMediaId: couple.photo_media_id,
            memberCount: members,
            members: people.map((p) => ({
              id: p.id,
              fullName: p.full_name,
              avatarMediaId: p.avatar_media_id,
            })),
          }
        : null,
    });
  } catch (error) {
    return handleError(error);
  }
}
