import 'package:flutter/material.dart';
import '../../services/edge_client.dart';

class PublishCIScreen extends StatefulWidget {
  final String owner, repo;
  const PublishCIScreen({super.key, required this.owner, required this.repo});
  @override State<PublishCIScreen> createState() => _PublishCIScreenState();
}

class _PublishCIScreenState extends State<PublishCIScreen> {
  String? runId, status, conclusion, logsUrl;
  List<dynamic> artifacts = [];
  final versionCtrl = TextEditingController(text: '1.0.0+1');
  final notesCtrl   = TextEditingController(text: 'Initial preview');
  bool busy = false;

  Future<void> _dispatch() async {
    setState(() { busy = true; });
    try {
      final r = await EdgeClient.post('github_dispatch_build', {
        'owner': widget.owner, 'repo': widget.repo,
        'inputs': {'platform':'flutter','version':versionCtrl.text,'release_notes':notesCtrl.text}
      });
      setState(() { runId = '${r['runId']}'; });
    } catch (e) { ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Start feilet: $e'))); }
    finally { setState(() { busy = false; }); }
  }

  Future<void> _refresh() async {
    if (runId == null) return;
    final r = await EdgeClient.get('github_actions_status', {'owner':widget.owner,'repo':widget.repo,'runId':runId!});
    setState(() {
      status = r['status'] as String?; conclusion = r['conclusion'] as String?;
      logsUrl = r['logsUrl'] as String?; artifacts = (r['artifacts'] as List?) ?? [];
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publisering (CI)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          TextField(controller: versionCtrl, decoration: const InputDecoration(labelText: 'Versjon (pubspec)')),
          TextField(controller: notesCtrl,   decoration: const InputDecoration(labelText: 'Release-notater')),
          const SizedBox(height: 8),
          Row(children: [
            FilledButton.icon(onPressed: busy?null:_dispatch, icon: const Icon(Icons.play_arrow), label: const Text('Start build')),
            const SizedBox(width: 8),
            OutlinedButton.icon(onPressed: _refresh, icon: const Icon(Icons.refresh), label: const Text('Oppdater status')),
          ]),
          const Divider(),
          if (runId != null) Text('Run: $runId'),
          if (status != null) Text('Status: $status • Resultat: ${conclusion ?? '-'}'),
          if (logsUrl != null) SelectableText('Logger: $logsUrl'),
          Expanded(child: ListView.builder(
            itemCount: artifacts.length,
            itemBuilder: (_, i) {
              final a = artifacts[i] as Map<String, dynamic>;
              return ListTile(
                title: Text(a['name'] ?? 'artifact'),
                subtitle: Text('size: ${a['size_in_bytes'] ?? '?'}'),
                trailing: const Icon(Icons.download),
                onTap: () {},
              );
            }))
        ]),
      ),
    );
  }
}
