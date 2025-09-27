import 'package:flutter/material.dart';
import '../../services/edge_client.dart';

class HomePromptScreen extends StatefulWidget {
  const HomePromptScreen({super.key});
  @override State<HomePromptScreen> createState() => _HomePromptScreenState();
}

class _HomePromptScreenState extends State<HomePromptScreen> {
  String log = '';
  bool busy = false;

  Future<void> _connectGithub() async {
    setState(() { busy = true; log = 'Starter GitHub OAuth...\n'; });
    try {
      final r = await EdgeClient.post('github_oauth_start', {});
      final url = r['url'] as String;
      setState(() { log += 'Åpne: '+url+'\nFullfør i nettleser og gå tilbake hit.\n'; });
    } catch (e) {
      setState(() { log += 'FEIL: $e\n'; });
    } finally { setState(() { busy = false; }); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI App-bygger')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('Koble GitHub, opprett repo & kjør CI – uten å forlate appen.'),
          const SizedBox(height: 12),
          FilledButton(onPressed: busy?null:_connectGithub, child: const Text('Koble GitHub')),
          const SizedBox(height: 12),
          Expanded(child: SingleChildScrollView(child: Text(log))),
        ]),
      ),
    );
  }
}
