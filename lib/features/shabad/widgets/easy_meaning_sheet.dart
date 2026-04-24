import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../listener/providers/listener_providers.dart';
import '../models/shabad.dart';

/// Modal bottom sheet that uses the on-device LLM to produce an easy,
/// plain-English explanation of the given shabad (or a passage of it).
Future<void> showEasyMeaningSheet(
  BuildContext context, {
  required Shabad shabad,
  int? fromLine,
  int? toLine,
}) {
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _EasyMeaningSheet(
      shabad: shabad,
      fromLine: fromLine,
      toLine: toLine,
    ),
  );
}

class _EasyMeaningSheet extends ConsumerStatefulWidget {
  const _EasyMeaningSheet({
    required this.shabad,
    this.fromLine,
    this.toLine,
  });
  final Shabad shabad;
  final int? fromLine;
  final int? toLine;

  @override
  ConsumerState<_EasyMeaningSheet> createState() => _EasyMeaningSheetState();
}

class _EasyMeaningSheetState extends ConsumerState<_EasyMeaningSheet> {
  String? _explanation;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _generate();
  }

  Future<void> _generate() async {
    setState(() => _loading = true);
    final from = widget.fromLine ?? 0;
    final to = widget.toLine ?? widget.shabad.lines.length - 1;
    final slice = widget.shabad.lines.sublist(from, to + 1);
    final gurmukhi = slice.map((l) => l.gurmukhi).join('\n');
    final literal = slice.map((l) => l.translation).join(' ');
    final llm = ref.read(llmServiceProvider);
    final explanation = await llm.explainShabad(
      gurmukhi: gurmukhi,
      literalTranslation: literal,
    );
    if (mounted) {
      setState(() {
        _explanation = explanation;
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      heightFactor: 0.85,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.auto_awesome_rounded),
                const SizedBox(width: 8),
                Text('Easy meaning',
                    style: Theme.of(context).textTheme.titleLarge),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'A plain-English explanation of the shabad, generated on device.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            Expanded(
              child: _loading
                  ? const Center(child: CircularProgressIndicator())
                  : SingleChildScrollView(
                      child: Text(
                        _explanation ?? '',
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            FilledButton.tonalIcon(
              onPressed: _loading ? null : _generate,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Regenerate'),
            ),
          ],
        ),
      ),
    );
  }
}
