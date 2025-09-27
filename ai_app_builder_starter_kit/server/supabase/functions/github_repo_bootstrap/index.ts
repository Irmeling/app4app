import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { gh, b64 } from "../_lib/github.ts";

const WORKFLOW = `name: Flutter CI
on:
  workflow_dispatch:
    inputs:
      platform: { required: true, type: choice, options: [flutter, react_native], default: flutter }
      version:  { required: true, type: string }
      release_notes: { required: false, type: string, default: "" }
jobs:
  android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '3.24.0' }
      - name: Deps
        working-directory: apps/app_flutter
        run: flutter pub get
      - name: Analyze
        working-directory: apps/app_flutter
        run: flutter analyze
      - name: Test
        working-directory: apps/app_flutter
        run: flutter test --coverage
      - name: Build AAB
        working-directory: apps/app_flutter
        run: flutter build appbundle --release
      - uses: actions/upload-artifact@v4
        with: { name: app-release.aab, path: apps/app_flutter/build/app/outputs/bundle/release/app-release.aab }
  ios:
    runs-on: macos-14
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '3.24.0' }
      - name: Build IPA (no codesign)
        working-directory: apps/app_flutter
        run: flutter build ipa --no-codesign --release
      - uses: actions/upload-artifact@v4
        with: { name: app-no-sign.ipa, path: apps/app_flutter/build/ios/ipa/*.ipa }
`;

serve(async (req) => {
  const { owner, repo, projectId, platform } = await req.json();
  const token = Deno.env.get('GITHUB_TEST_TOKEN')!; // Bytt til brukerens lagrede token
  // 1) Opprett repo (private)
  await gh(`/user/repos`, token, { method: 'POST', body: JSON.stringify({ name: repo, private: true, auto_init: true })});
  // 2) Minimal Flutter-app under apps/app_flutter
  const base = `apps/app_flutter`;
  await gh(`/repos/${owner}/${repo}/contents/${base}/pubspec.yaml`, token, {
    method: 'PUT', body: JSON.stringify({ message: 'chore: bootstrap flutter app', content: b64(`name: app_flutter
environment: { sdk: ">=3.4.0 <4.0.0" }
dependencies: { flutter: { sdk: flutter } }
flutter: { uses-material-design: true }
`) })
  });
  await gh(`/repos/${owner}/${repo}/contents/${base}/lib/main.dart`, token, {
    method: 'PUT', body: JSON.stringify({ message: 'feat: main', content: b64(`import 'package:flutter/material.dart';
void main() => runApp(const MaterialApp(home: Scaffold(body: Center(child: Text('Hello from template')))));
`) })
  });
  // 3) Workflow
  await gh(`/repos/${owner}/${repo}/contents/.github/workflows/build.yml`, token, {
    method: 'PUT', body: JSON.stringify({ message: 'ci: add flutter workflow', content: b64(WORKFLOW) })
  });
  return new Response(JSON.stringify({ defaultBranch: 'main', commitSha: 'bootstrap' }), { headers: { 'content-type':'application/json' }});
});
