import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
serve(async (req) => {
  const { owner, repo, inputs } = await req.json();
  const token = Deno.env.get('GITHUB_TEST_TOKEN')!;
  const r = await fetch(`https://api.github.com/repos/${owner}/${repo}/actions/workflows/build.yml/dispatches`, {
    method: 'POST',
    headers: { 'authorization': `Bearer ${token}`, 'accept': 'application/vnd.github+json' },
    body: JSON.stringify({ ref: 'main', inputs })
  });
  if (!r.ok) return new Response(await r.text(), { status: r.status });
  const runs = await fetch(`https://api.github.com/repos/${owner}/${repo}/actions/runs?per_page=1`, {
    headers: { 'authorization': `Bearer ${token}` }
  }).then(r=>r.json());
  const runId = runs.workflow_runs?.[0]?.id;
  return new Response(JSON.stringify({ runId }), { headers: { 'content-type':'application/json' }});
});
