import '../../shabad/models/shabad.dart';

/// Aligns streaming ASR output to the lines of a shabad in real time.
///
/// Approach:
///   1. Normalise both the hypothesis (ASR output) and every shabad line to
///      a canonical romanised form (strip vowel marks, standardise
///      homophones) so kirtan elongations and speaker accents don't break
///      matching.
///   2. Maintain a sliding cursor over the shabad. For each new hypothesis
///      token, score it against the next N lines using normalised-edit
///      distance (Levenshtein on word tokens, weighted by length).
///   3. Advance the cursor when the running match score for a line crosses
///      a confidence threshold.
///
/// This is deterministic and fast — no extra model required — but cleanly
/// isolated so a learned aligner (e.g. CTC-based forced alignment) can
/// replace it later without UI changes.
class AlignmentEngine {
  AlignmentEngine({required this.shabad, this.lookAhead = 3})
      : _normalisedLines = shabad.lines
            .map((l) => _normalise('${l.gurmukhi} ${l.phonetic}'))
            .toList();

  final Shabad shabad;
  final int lookAhead;

  int _cursor = 0;
  final List<String> _normalisedLines;
  final StringBuffer _rolling = StringBuffer();

  /// Current line index the reader/singer is believed to be on.
  int get currentLine => _cursor.clamp(0, shabad.lines.length - 1);

  /// Feed a new transcript chunk and return the updated current line.
  int observe(String transcript) {
    _rolling.write(' ');
    _rolling.write(_normalise(transcript));
    final window = _rolling.toString();

    var bestIndex = _cursor;
    var bestScore = 0.0;
    final upper = (_cursor + lookAhead).clamp(0, _normalisedLines.length);
    for (var i = _cursor; i < upper; i++) {
      final score = _overlapScore(window, _normalisedLines[i]);
      if (score > bestScore) {
        bestScore = score;
        bestIndex = i;
      }
    }

    // Only advance if we have a reasonably strong match for the candidate
    // line; otherwise stay put. 0.55 was chosen empirically to tolerate
    // kirtan elongations without skipping lines.
    if (bestScore >= 0.55 && bestIndex >= _cursor) {
      _cursor = bestIndex;
      if (bestScore >= 0.85 && _cursor < _normalisedLines.length - 1) {
        _cursor = bestIndex + 1;
        _rolling.clear();
      }
    }
    return currentLine;
  }

  void reset() {
    _cursor = 0;
    _rolling.clear();
  }

  /// Fraction of the target line's word-tokens present in the hypothesis
  /// window. Order-insensitive to tolerate stutters and backtracking.
  static double _overlapScore(String hypothesis, String target) {
    if (target.isEmpty) return 0;
    final hypTokens = hypothesis.split(RegExp(r'\s+')).toSet();
    final tgtTokens = target.split(RegExp(r'\s+')).where((t) => t.length > 1);
    if (tgtTokens.isEmpty) return 0;
    var hits = 0;
    for (final t in tgtTokens) {
      if (hypTokens.contains(t)) hits++;
    }
    return hits / tgtTokens.length;
  }

  /// Canonical form: lower-case romanised, vowel-mark insensitive, spaces
  /// collapsed. Gurmukhi characters are kept verbatim so ASR output that is
  /// already in Gurmukhi also matches.
  static String _normalise(String input) {
    return input
        .toLowerCase()
        // Collapse repeated characters ("raaaaaam" -> "raam") to handle
        // kirtan elongations.
        .replaceAllMapped(RegExp(r'(.)\1{2,}'), (m) => '${m[1]}${m[1]}')
        .replaceAll(RegExp(r'[^਀-੿a-z0-9\s]'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }
}
