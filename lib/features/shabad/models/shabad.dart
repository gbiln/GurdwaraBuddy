/// A single line of a shabad. Kept flat to make streaming alignment cheap.
class ShabadLine {
  const ShabadLine({
    required this.index,
    required this.gurmukhi,
    required this.phonetic,
    required this.translation,
  });

  /// Zero-based position within the shabad.
  final int index;

  /// Original Gurmukhi text.
  final String gurmukhi;

  /// Romanised English phonetic — approximation of how the line sounds.
  final String phonetic;

  /// Literal English translation (from Sant Singh Khalsa / SikhiToTheMax).
  final String translation;

  Map<String, dynamic> toJson() => {
        'index': index,
        'gurmukhi': gurmukhi,
        'phonetic': phonetic,
        'translation': translation,
      };

  factory ShabadLine.fromJson(Map<String, dynamic> json) => ShabadLine(
        index: json['index'] as int,
        gurmukhi: json['gurmukhi'] as String,
        phonetic: json['phonetic'] as String,
        translation: json['translation'] as String,
      );
}

class Shabad {
  const Shabad({
    required this.id,
    required this.title,
    required this.raag,
    required this.author,
    required this.lines,
  });

  final String id;
  final String title;
  final String raag;
  final String author;
  final List<ShabadLine> lines;

  factory Shabad.fromJson(Map<String, dynamic> json) => Shabad(
        id: json['id'] as String,
        title: json['title'] as String,
        raag: json['raag'] as String,
        author: json['author'] as String,
        lines: (json['lines'] as List)
            .cast<Map<String, dynamic>>()
            .map(ShabadLine.fromJson)
            .toList(),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'raag': raag,
        'author': author,
        'lines': lines.map((l) => l.toJson()).toList(),
      };
}
