import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../providers/transcription_providers.dart';

class TranscriptionScreen extends ConsumerWidget {
  const TranscriptionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(transcriptionControllerProvider);
    final ctl = ref.read(transcriptionControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Punjabi transcription'),
        actions: [
          IconButton(
            onPressed: ctl.clear,
            icon: const Icon(Icons.delete_outline_rounded),
            tooltip: 'Clear',
          ),
        ],
      ),
      body: state.segments.isEmpty
          ? const _EmptyState()
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.segments.length,
              itemBuilder: (_, i) {
                final seg = state.segments[i];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        seg.punjabi,
                        style: AppTheme.gurmukhi(size: 22),
                      ),
                      const SizedBox(height: 4),
                      if (seg.english != null)
                        Text(
                          seg.english!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        )
                      else if (seg.isFinal)
                        Text(
                          'Translating…',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  fontStyle: FontStyle.italic,
                                  color: Theme.of(context)
                                      .colorScheme
                                      .outline),
                        )
                      else
                        Text(
                          '…',
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(
                                  color: Theme.of(context)
                                      .colorScheme
                                      .outline),
                        ),
                    ],
                  ),
                );
              },
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: () =>
                state.listening ? ctl.stop() : ctl.start(),
            icon:
                Icon(state.listening ? Icons.stop_rounded : Icons.mic_rounded),
            label: Text(state.listening
                ? 'Stop transcription'
                : 'Start transcription'),
          ),
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();
  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.record_voice_over_rounded, size: 64),
            const SizedBox(height: 12),
            Text(
              'Tap "Start transcription" and speak in Punjabi.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              'You\'ll see live Gurmukhi transcription with English translation underneath.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
