// room-maintenance — scheduled housekeeping for Word Battle.
//
// Closes overdue rounds, abandons games with no live players and expires idle
// rooms by calling the tested `maintain_rooms()` RPC with the service role.
// Schedule it (e.g. every minute) with Supabase Cron, or call it from pg_cron.
//
// The service role key is read from the function's environment on the server.
// It is NEVER shipped in the Android app.
//
// Requests must carry `Authorization: Bearer <MAINTENANCE_SECRET>`.
import { createClient } from "jsr:@supabase/supabase-js@2";

Deno.serve(async (req: Request): Promise<Response> => {
  const secret = Deno.env.get("MAINTENANCE_SECRET");
  const auth = req.headers.get("Authorization") ?? "";
  if (!secret || auth !== `Bearer ${secret}`) {
    return new Response(JSON.stringify({ error: "unauthorized" }), {
      status: 401,
      headers: { "Content-Type": "application/json" },
    });
  }

  const url = Deno.env.get("SUPABASE_URL");
  const serviceKey = Deno.env.get("SUPABASE_SERVICE_ROLE_KEY");
  if (!url || !serviceKey) {
    return new Response(JSON.stringify({ error: "server not configured" }), { status: 500 });
  }

  const admin = createClient(url, serviceKey, { auth: { persistSession: false } });
  const { data, error } = await admin.rpc("maintain_rooms");
  if (error) {
    console.error("maintain_rooms failed", error);
    return new Response(JSON.stringify({ error: error.message }), { status: 500 });
  }
  return new Response(JSON.stringify(data), { headers: { "Content-Type": "application/json" } });
});
