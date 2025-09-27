export async function gh(path: string, token: string, init?: RequestInit) {
  const r = await fetch(`https://api.github.com${path}`, {
    ...init,
    headers: { ...(init?.headers||{}), 'authorization': `Bearer ${token}`, 'accept':'application/vnd.github+json','x-github-api-version': '2022-11-28' }
  });
  if (!r.ok) throw new Error(`${r.status} ${await r.text()}`);
  return r.json();
}
export const b64 = (s: string) => btoa(unescape(encodeURIComponent(s)));
