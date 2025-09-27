import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
const clientId = Deno.env.get('GITHUB_CLIENT_ID')!;
const redirectUri = Deno.env.get('GITHUB_REDIRECT_URI')!;
serve((_req) => {
  const state = crypto.randomUUID();
  const u = new URL('https://github.com/login/oauth/authorize');
  u.searchParams.set('client_id', clientId);
  u.searchParams.set('redirect_uri', redirectUri);
  u.searchParams.set('scope', 'repo workflow');
  u.searchParams.set('state', state);
  return new Response(JSON.stringify({ url: u.toString() }), { headers: { 'content-type':'application/json' }});
});
