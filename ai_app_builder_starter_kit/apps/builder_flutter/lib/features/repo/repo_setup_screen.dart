import 'package:flutter/material.dart';
import '../../services/edge_client.dart';

class RepoSetupScreen extends StatefulWidget {
  final String projectId;
  const RepoSetupScreen({super.key, required this.projectId});
  @override State<RepoSetupScreen> createState() => _RepoSetupScreenState();
}

class _RepoSetupScreenState extends State<RepoSetupScreen> {
  final ownerCtrl = TextEditingController();
  final repoCtrl  = TextEditingController();
  bool busy = false;
  String log = '';

  Future<void> _bootstrap() async {
    setState(() { busy = true; log = 'Oppretter repo og committer templater…\n'; });
    try {
      final r = await EdgeClient.post('github_repo_bootstrap', {
        'owner': ownerCtrl.text.trim(),
        'repo': repoCtrl.text.trim(),
        'projectId': widget.projectId,
        'platform': 'flutter'
      });
      setState(() { log += 'OK: ${r['defaultBranch']} @ ${r['commitSha']}\n'; });
    } catch (e) {
      setState(() { log += 'FEIL: $e\n'; });
    } finally { setState(() { busy = false; }); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Repo & CI')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(children: [
          TextField(controller: ownerCtrl, decoration: const InputDecoration(labelText: 'GitHub owner/org')),
          TextField(controller: repoCtrl,  decoration: const InputDecoration(labelText: 'Repo-navn')),
          const SizedBox(height: 8),
          FilledButton.icon(onPressed: busy?null:_bootstrap, icon: const Icon(Icons.cloud_upload), label: const Text('Opprett & push')),
          const SizedBox(height: 8),
          Expanded(child: SingleChildScrollView(child: Text(log))),
        ]),
      ),
    );
  }
}
