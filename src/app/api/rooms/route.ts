import { randomUUID } from "node:crypto";
import { requireCouple } from "@/lib/couple";
import { sql } from "@/lib/db";
import { fail, handleError, json, makeCode } from "@/lib/http";
import { touchMember } from "@/lib/rooms";
import { requireUser } from "@/lib/session";

export async function POST() {
  try {
    const user = await requireUser();
    const couple = await requireCouple(user.id);
    const id = randomUUID();
    let code = makeCode();
    for (let i = 0; i < 6; i += 1) {
      const clash = await sql("select id from rooms where code = $1", [code]);
      if (!clash.length) break;
      code = makeCode();
    }
    await sql("insert into rooms (id, couple_id, code, created_by) values ($1, $2, $3, $4)", [
      id,
      couple.id,
      code,
      user.id,
    ]);
    await touchMember(id, user.id);
    return json({ code });
  } catch (error) {
    const status = (error as { status?: number }).status;
    if (status) return fail((error as Error).message, status);
    return handleError(error);
  }
}
