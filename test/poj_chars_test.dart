import 'package:flutter_test/flutter_test.dart';
import 'package:teclado_taiwanes/data/poj_chars.dart';
import 'package:teclado_taiwanes/data/poj_fonts.dart';

void main() {
  test('8 linhas x 6 tons e o til', () {
    expect(toneHeaders.length, 7);
    expect(toneMarks.length, 7);
    expect(pojRows.length, 8);
    for (final r in pojRows) {
      expect(r.length, 7);
    }
    expect(pojRows[0][6].lower, 'ã');
    expect(pojRows[7][6].upper, 'Ñ');
  });

  group('fonte antiga (Taiwanese Serif)', () {
    final legacy = pojFonts.firstWhere((f) => f.name == 'Taiwanese Serif');

    test('troca pelo código que a fonte desenha', () {
      expect(legacy.encode('a̍'), 'ã');
      expect(legacy.encode('o͘'), '¬');
      expect(legacy.encode('O̍͘'), '«');
      expect(legacy.encode('m̄'), '˜');
      expect(legacy.encode('ᴺ'), 'ⁿ');
    });

    test('o que a fonte já aceita em Unicode não muda', () {
      for (final t in ['a', 'á', 'ā', 'ḿ', 'ǹ', 'ⁿ']) {
        expect(legacy.encode(t), t);
      }
    });

    test('todo tom 2 a 8 de toda letra sai num código só', () {
      for (final row in pojRows) {
        for (final key in row.take(5)) {
          expect(legacy.encode(key.lower).runes.length, 1, reason: key.lower);
          expect(legacy.encode(key.upper).runes.length, 1, reason: key.upper);
        }
      }
    });

    test('fonte Unicode não troca nada', () {
      expect(pojFonts.first.encode('o̍͘'), 'o̍͘');
    });
  });

  test('valores exatos', () {
    expect(pojRows[0][0].lower, 'á');
    expect(pojRows[0][4].lower, 'a̍');
    expect(pojRows[4][4].lower, 'o̍͘');
    expect(pojRows[4][4].upper, 'O̍͘');
    expect(pojRows[7][1].upper, 'Ǹ');
    expect(ohNoTone.lower, 'o͘');
    expect(nasal.upper, 'ᴺ');
  });

  test('maiúscula de toda tecla é diferente da minúscula', () {
    for (final r in pojRows) {
      for (final k in r) {
        expect(k.upper, isNot(k.lower));
      }
    }
  });

  test('8 letras base na ordem das linhas', () {
    expect(baseLetters.map((k) => k.lower).join(' '), 'a e i o o͘ u m n');
    expect(baseLetters[4].upper, 'O͘');
  });

  test('marca de cada tom combina com o caractere digitado', () {
    // 5 = circunflexo (ˆ), 9 = caron (ˇ); nunca trocados.
    expect(toneMarks[2], 'ˆ');
    expect(toneMarks[5], 'ˇ');
    expect(pojRows[0][2].lower, 'â');
    expect(pojRows[0][5].lower, 'ǎ');
    // m e n no tom 9 também levam o V, não a meia-lua.
    expect(pojRows[6][5].lower, 'm̌');
    expect(pojRows[7][5].lower, 'ň');
    for (final row in pojRows) {
      expect(row[5].lower.contains('̆'), isFalse);
    }
  });
}
