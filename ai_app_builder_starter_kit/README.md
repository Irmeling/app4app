# AI App Builder – Starter Kit (Flutter + Supabase + GitHub Actions)

Dette repoet gir deg et komplett utgangspunkt for å bygge *App-byggeren* din:
- Flutter-app (apps/builder_flutter)
- Supabase (server/supabase: migrasjoner + Edge Functions)
- Templates for genererte Flutter-apper (packages/templates/flutter)
- GitHub Actions (CI) for bygg/test/artefakter

## Kom i gang

### 1) Klargjør Supabase (lokalt eller i skyen)
- Installer Supabase CLI, kjør:
```bash
supabase start
supabase db reset
supabase functions deploy github_oauth_start
supabase functions deploy github_oauth_callback
supabase functions deploy github_repo_bootstrap
supabase functions deploy github_dispatch_build
supabase functions deploy github_actions_status
```
- Sett hemmeligheter (erstatt verdier):
```bash
supabase secrets set   GITHUB_CLIENT_ID=xxx   GITHUB_CLIENT_SECRET=xxx   GITHUB_REDIRECT_URI=https://<project>.supabase.co/functions/v1/github_oauth_callback   GITHUB_TEST_TOKEN=ghp_xxx   SUPABASE_URL=https://<project>.supabase.co   SUPABASE_SERVICE_ROLE_KEY=<service-role-key>
```

### 2) Kjør Flutter-appen (lokalt)
```bash
cd apps/builder_flutter
flutter pub get
flutter run   --dart-define=SUPABASE_URL=$SUPABASE_URL   --dart-define=SUPABASE_ANON_KEY=$SUPABASE_ANON_KEY   --dart-define=SENTRY_DSN=
```

### 3) GitHub Actions
- Push dette repoet til GitHub.
- Actions vil bygge Android APK/AAB og iOS IPA (no-codesign).
- Artefakter vises i Actions.

Se `docs/SETUP.md` for mer.
