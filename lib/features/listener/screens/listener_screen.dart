import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/ml/asr_service.dart';
import '../../shabad/widgets/shabad_line_tile.dart';
import '../providers/listener_providers.dart';

class ListenerScreen extends ConsumerStatefulWidget {
  const ListenerScreen({super.key});

  @override
  ConsumerState<ListenerScreen> createState() => _ListenerScreenState();
}

class _ListenerScreenState extends ConsumerState<ListenerScreen> {
  final _scroll = ItemScrollAnchor();

  @override
  void initState() {
    super.initState();
    // Preload a sample shabad. A future ticket covers a corpus browser so
    // the user can pick any shabad; for now we start on "Japji Sahib p1".
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(listenerControllerProvider.notifier).loadShabad('japji-1');
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(listenerControllerProvider);
    final ctl = ref.read(listenerControllerProvider.notifier);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Listen to Gurbani'),
        actions: [
          PopupMenuButton<AsrMode>(
            icon: const Icon(Icons.tune_rounded),
            onSelected: ctl.setMode,
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: AsrMode.hukamnama,
                child: Text('Hukamnama (spoken)'),
              ),
              PopupMenuItem(
                value: AsrMode.kirtan,
                child: Text('Kirtan (sung)'),
              ),
            ],
          ),
        ],
      ),
      body: state.shabad == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _ModeBanner(mode: state.mode),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.only(bottom: 140),
                    itemCount: state.shabad!.lines.length,
                    itemBuilder: (_, i) => ShabadLineTile(
                      line: state.shabad!.lines[i],
                      active: i == state.currentLine,
                      onTap: () => ctl.seekTo(i),
                      anchor: i == state.currentLine ? _scroll : null,
                    ),
                  ),
                ),
              ],
            ),
      bottomNavigationBar: _ListenerControls(
        listening: state.listening,
        partial: state.partialTranscript,
        onToggle: () => state.listening ? ctl.stop() : ctl.start(),
      ),
    );
  }
}

class _ModeBanner extends StatelessWidget {
  const _ModeBanner({required this.mode});
  final AsrMode mode;

  @override
  Widget build(BuildContext context) {
    final label = switch (mode) {
      AsrMode.hukamnama => 'Hukamnama mode · speech-tuned',
      AsrMode.kirtan => 'Kirtan mode · music-robust',
      AsrMode.conversation => 'Conversation mode',
    };
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
      color: Theme.of(context).colorScheme.primaryContainer,
      child: Text(
        label,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelMedium,
      ),
    );
  }
}

class _ListenerControls extends StatelessWidget {
  const _ListenerControls({
    required this.listening,
    required this.partial,
    required this.onToggle,
  });
  final bool listening;
  final String partial;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: Theme.of(context).dividerColor,
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (partial.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  partial,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            FilledButton.icon(
              onPressed: onToggle,
              icon: Icon(listening ? Icons.stop_rounded : Icons.mic_rounded),
              label: Text(listening ? 'Stop listening' : 'Start listening'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Marker used by ShabadLineTile so the active line can be scrolled into
/// view later (hook for upcoming auto-scroll ticket).
class ItemScrollAnchor {}
