import { json } from "@/lib/http";

export async function GET() {
  return json({
    version: "1.0.0",
    name: "LoveStory",
    ok: true,
  });
}
