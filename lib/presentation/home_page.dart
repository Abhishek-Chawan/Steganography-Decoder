import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers.dart';

class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(decodeProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Hidden Audio Decoder')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('Tap the button to decode the hidden message from the WAV asset.', style: TextStyle(fontSize: 16)),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: state.loading ? null : () => ref.read(decodeProvider.notifier).decode(),
              icon: const Icon(Icons.play_arrow),
              label: const Text('Decode audio'),
            ),
            const SizedBox(height: 24),
            if (state.loading) const LinearProgressIndicator(),
            if (state.error != null) Text(state.error!, style: const TextStyle(color: Colors.red)),
            if (state.result != null) ...[
              const Text('Decoded Message:', style: TextStyle(fontWeight: FontWeight.bold)),
              SelectableText(state.result!.text, style: const TextStyle(fontSize: 20)),
              const SizedBox(height: 16),
              const Text('Symbols:'),
              Expanded(
                child: ListView.builder(
                  itemCount: state.result!.symbols.length,
                  itemBuilder: (context, i){
                    final s = state.result!.symbols[i];
                    return ListTile(
                      dense: true,
                      leading: Text('${i+1}'),
                      title: Text("'${s.char}'  •  ${s.freqHz.toStringAsFixed(0)} Hz"),
                      subtitle: Text('t=${s.startSec.toStringAsFixed(3)}s → ${s.endSec.toStringAsFixed(3)}s'),
                    );
                  },
                ),
              )
            ]
          ],
        ),
      ),
    );
  }
}
