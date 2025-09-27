import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
serve(async (req) => {
  const u = new URL(req.url);
  const owner = u.searchParams.get('owner')!;
  const repo  = u.searchParams.get('repo')!;
  const runId = u.searchParams.get('runId')!;
  const token = Deno.env.get('GITHUB_TEST_TOKEN')!;
  const run = await fetch(`https://api.github.com/repos/${owner}/${repo}/actions/runs/${runId}`, {
    headers: { 'authorization': `Bearer ${token}` }
  }).then(r=>r.json());
  const arts = await fetch(`https://api.github.com/repos/${owner}/${repo}/actions/runs/${runId}/artifacts`, {
    headers: { 'authorization': `Bearer ${token}` }
  }).then(r=>r.json());
  return new Response(JSON.stringify({
    status: run.status, conclusion: run.conclusion, logsUrl: run.html_url, artifacts: arts.artifacts
  }), { headers: { 'content-type':'application/json' }});
});
