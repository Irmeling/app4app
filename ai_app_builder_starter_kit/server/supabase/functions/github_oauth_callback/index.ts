import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
const clientId = Deno.env.get('GITHUB_CLIENT_ID')!;
const clientSecret = Deno.env.get('GITHUB_CLIENT_SECRET')!;
serve(async (req) => {
  const u = new URL(req.url);
  const code = u.searchParams.get('code')!;
  const tokenResp = await fetch('https://github.com/login/oauth/access_token', {
    method: 'POST', headers: { 'Accept':'application/json' },
    body: new URLSearchParams({ client_id: clientId, client_secret: clientSecret, code })
  }).then(r=>r.json());
  const accessToken = tokenResp.access_token as string;
  // TODO: lagre kryptert token i 'connections' og koble til auth.uid()
  return new Response('Login fullført – gå tilbake til appen.', { headers: { 'content-type':'text/plain' }});
});
