import 'package:flutter_test/flutter_test.dart';
import 'package:gurdwara_buddy/features/listener/services/alignment_engine.dart';
import 'package:gurdwara_buddy/features/shabad/models/shabad.dart';

void main() {
  final shabad = Shabad(
    id: 'test',
    title: 'test',
    raag: 'test',
    author: 'test',
    lines: const [
      ShabadLine(
        index: 0,
        gurmukhi: 'ੴ ਸਤਿ ਨਾਮੁ',
        phonetic: 'Ik Oankaar Sat Naam',
        translation: 'One Universal Creator Truth Is The Name',
      ),
      ShabadLine(
        index: 1,
        gurmukhi: 'ਆਦਿ ਸਚੁ',
        phonetic: 'Aad sach',
        translation: 'True in the primal beginning',
      ),
      ShabadLine(
        index: 2,
        gurmukhi: 'ਹੈ ਭੀ ਸਚੁ',
        phonetic: 'Hai bhee sach',
        translation: 'True here and now',
      ),
    ],
  );

  test('stays on first line until transcript matches', () {
    final engine = AlignmentEngine(shabad: shabad);
    expect(engine.currentLine, 0);
    engine.observe('mumble mumble');
    expect(engine.currentLine, 0);
  });

  test('advances when transcript matches', () {
    final engine = AlignmentEngine(shabad: shabad);
    engine.observe('ik oankaar sat naam');
    // Strong match on line 0 should advance the cursor beyond it.
    expect(engine.currentLine >= 1, isTrue);
  });

  test('tolerates kirtan elongation', () {
    final engine = AlignmentEngine(shabad: shabad);
    engine.observe('iiiik oaaankaaar saaat naaaaam');
    expect(engine.currentLine >= 1, isTrue);
  });
}
