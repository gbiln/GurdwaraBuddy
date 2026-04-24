import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/shabad.dart';

/// Loads shabads from the bundled corpus.
///
/// For now the corpus is a small handful of starter shabads shipped as JSON
/// in `assets/corpus/`. A future task will import the complete GGS corpus
/// (e.g. via the `GurmukhiData` open dataset) into a local SQLite database
/// for fast search and streaming.
class ShabadRepository {
  ShabadRepository();

  final Map<String, Shabad> _cache = {};

  Future<Shabad> load(String id) async {
    if (_cache.containsKey(id)) return _cache[id]!;
    final raw =
        await rootBundle.loadString('assets/corpus/shabads/$id.json');
    final shabad = Shabad.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    _cache[id] = shabad;
    return shabad;
  }

  Future<List<ShabadSummary>> list() async {
    final raw = await rootBundle.loadString('assets/corpus/index.json');
    final list = (jsonDecode(raw) as List).cast<Map<String, dynamic>>();
    return list.map(ShabadSummary.fromJson).toList();
  }
}

class ShabadSummary {
  const ShabadSummary({
    required this.id,
    required this.title,
    required this.firstLine,
  });
  final String id;
  final String title;
  final String firstLine;

  factory ShabadSummary.fromJson(Map<String, dynamic> json) => ShabadSummary(
        id: json['id'] as String,
        title: json['title'] as String,
        firstLine: json['firstLine'] as String,
      );
}
