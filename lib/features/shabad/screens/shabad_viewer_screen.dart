import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../listener/providers/listener_providers.dart';
import '../models/shabad.dart';
import '../widgets/easy_meaning_sheet.dart';
import '../widgets/shabad_line_tile.dart';

class ShabadViewerScreen extends ConsumerStatefulWidget {
  const ShabadViewerScreen({super.key, required this.shabadId});
  final String shabadId;

  @override
  ConsumerState<ShabadViewerScreen> createState() =>
      _ShabadViewerScreenState();
}

class _ShabadViewerScreenState extends ConsumerState<ShabadViewerScreen> {
  Shabad? _shabad;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final s = await ref
          .read(shabadRepositoryProvider)
          .load(widget.shabadId);
      setState(() {
        _shabad = s;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = '$e';
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_error != null || _shabad == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Shabad')),
        body: Center(child: Text(_error ?? 'Not found')),
      );
    }
    final shabad = _shabad!;
    return Scaffold(
      appBar: AppBar(
        title: Text(shabad.title),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome_rounded),
            tooltip: 'Easy meaning',
            onPressed: () => showEasyMeaningSheet(context, shabad: shabad),
          ),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: shabad.lines.length + 1,
        itemBuilder: (_, i) {
          if (i == 0) {
            return Padding(
              padding:
                  const EdgeInsets.fromLTRB(20, 12, 20, 4),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Raag: ${shabad.raag}',
                      style: Theme.of(context).textTheme.labelMedium),
                  Text('By: ${shabad.author}',
                      style: Theme.of(context).textTheme.labelMedium),
                ],
              ),
            );
          }
          final line = shabad.lines[i - 1];
          return ShabadLineTile(line: line, active: false);
        },
      ),
    );
  }
}
