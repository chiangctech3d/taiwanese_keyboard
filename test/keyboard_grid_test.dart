import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:teclado_taiwanes/data/poj_fonts.dart';
import 'package:teclado_taiwanes/ui/font_choice.dart';
import 'package:teclado_taiwanes/ui/keyboard_grid.dart';

import 'fakes/fakes.dart';

void main() {
  late FakeTyper typer;
  late FakeKeyboardState keys;
  late List<String> fallback;

  Future<void> pumpGrid(
    WidgetTester tester, {
    bool typeResult = true,
    FontController? font,
  }) async {
    typer = FakeTyper(result: typeResult);
    keys = FakeKeyboardState();
    fallback = [];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KeyboardGrid(
            typer: typer,
            keyboardState: keys,
            onFallback: fallback.add,
            font: font,
          ),
        ),
      ),
    );
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pump();
  }

  testWidgets('letra sem acento digita a letra simples', (tester) async {
    await pumpGrid(tester);
    await tap(tester, 'letter-0');
    await tap(tester, 'letter-4');
    expect(typer.typed, ['a', 'o͘']);
  });

  testWidgets('acento + letra digita a combinação e desmarca o acento', (
    tester,
  ) async {
    await pumpGrid(tester);
    await tap(tester, 'tone-0');
    await tap(tester, 'letter-0');
    await tap(tester, 'letter-0');
    expect(typer.typed, ['á', 'a']);
  });

  testWidgets('clicar no acento de novo desmarca', (tester) async {
    await pumpGrid(tester);
    await tap(tester, 'tone-0');
    await tap(tester, 'tone-0');
    await tap(tester, 'letter-0');
    expect(typer.typed, ['a']);
  });

  testWidgets('outro acento substitui o escolhido', (tester) async {
    await pumpGrid(tester);
    await tap(tester, 'tone-0');
    await tap(tester, 'tone-3');
    await tap(tester, 'letter-1');
    expect(typer.typed, ['ē']);
  });

  testWidgets('letras mostram o resultado do acento escolhido', (tester) async {
    await pumpGrid(tester);
    expect(find.text('á'), findsNothing);
    await tap(tester, 'tone-0');
    expect(find.text('á'), findsOneWidget);
  });

  testWidgets('combinante enviado inteiro', (tester) async {
    await pumpGrid(tester);
    await tap(tester, 'tone-4');
    await tap(tester, 'letter-4');
    expect(typer.typed, ['o̍͘']);
  });

  testWidgets('nasal fica desativado enquanto há acento escolhido', (
    tester,
  ) async {
    await pumpGrid(tester);
    await tap(tester, 'tone-0');
    await tap(tester, 'nasal');
    expect(typer.typed, isEmpty);
    await tap(tester, 'letter-0');
    expect(typer.typed, ['á']);
    await tap(tester, 'nasal');
    expect(typer.typed, ['á', 'ⁿ']);
  });

  testWidgets('tooltip da letra diz o tom e o código', (tester) async {
    await pumpGrid(tester);
    await tap(tester, 'tone-2');
    final tip = tester.widget<Tooltip>(
      find.descendant(
        of: find.byKey(const Key('letter-0')),
        matching: find.byType(Tooltip),
      ),
    );
    expect(tip.message, 'â · tom 5 · U+00E2');
  });

  testWidgets('shift físico mostra e digita maiúscula', (tester) async {
    await pumpGrid(tester);
    keys.shift = true;
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.text('A'), findsOneWidget);
    await tap(tester, 'tone-4');
    await tap(tester, 'letter-4');
    await tap(tester, 'nasal');
    expect(typer.typed, ['O̍͘', 'ᴺ']);

    keys.shift = false;
    await tester.pump(const Duration(milliseconds: 40));
    expect(find.text('a'), findsOneWidget);
  });

  testWidgets('shift físico apertado logo antes do clique', (tester) async {
    await pumpGrid(tester);
    keys.shift = true; // sem esperar o polling
    await tap(tester, 'letter-0');
    expect(typer.typed, ['A']);
  });

  testWidgets('caps físico', (tester) async {
    await pumpGrid(tester);
    keys.caps = true;
    await tester.pump(const Duration(milliseconds: 40));
    await tap(tester, 'tone-1');
    await tap(tester, 'letter-7');
    expect(typer.typed, ['Ǹ']);
  });

  testWidgets('dica de tom no tooltip do acento', (tester) async {
    await pumpGrid(tester);
    final tip = tester.widget<Tooltip>(
      find.descendant(
        of: find.byKey(const Key('tone-4')),
        matching: find.byType(Tooltip),
      ),
    );
    expect(tip.message, startsWith('Tom 8'));
  });

  testWidgets('fallback quando digitar falha', (tester) async {
    await pumpGrid(tester, typeResult: false);
    await tap(tester, 'letter-0');
    expect(fallback, ['a']);
  });

  testWidgets('acentos sem círculo pontilhado', (tester) async {
    await pumpGrid(tester);
    expect(find.textContaining('◌'), findsNothing);
  });

  testWidgets('⇧ da tela vale para uma letra e depois solta', (tester) async {
    await pumpGrid(tester);
    await tap(tester, 'shift');
    expect(find.text('A'), findsOneWidget);
    await tap(tester, 'letter-0');
    await tap(tester, 'letter-0');
    expect(typer.typed, ['A', 'a']);
  });

  testWidgets('dois toques no ⇧ travam; outro solta', (tester) async {
    await pumpGrid(tester);
    await tap(tester, 'shift');
    await tap(tester, 'shift');
    await tap(tester, 'letter-0');
    await tap(tester, 'letter-0');
    expect(typer.typed, ['A', 'A']);
    await tester.pump(const Duration(milliseconds: 500));
    await tap(tester, 'shift');
    await tap(tester, 'letter-0');
    expect(typer.typed.last, 'a');
  });

  testWidgets('⌫ envia Backspace ao app em foco', (tester) async {
    await pumpGrid(tester);
    await tap(tester, 'backspace');
    expect(typer.backspaces, 1);
  });

  testWidgets('⌫ apertado repete', (tester) async {
    await pumpGrid(tester);
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('backspace'))),
    );
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 170));
    await gesture.up();
    await tester.pump();
    expect(typer.backspaces, greaterThanOrEqualTo(3));
  });

  testWidgets('til digita a letra com til', (tester) async {
    await pumpGrid(tester);
    await tap(tester, 'tone-6');
    await tap(tester, 'letter-0');
    await tap(tester, 'tone-6');
    await tap(tester, 'letter-7');
    expect(typer.typed, ['ã', 'ñ']);
  });

  group('fonte do texto', () {
    Future<FontController> fontAt(String name) async {
      SharedPreferences.setMockInitialValues({'font': name});
      return FontController.load();
    }

    testWidgets('lista troca a fonte, salva e volta às teclas', (tester) async {
      final font = await fontAt('Cambria');
      await pumpGrid(tester, font: font);
      expect(find.text('Cambria'), findsOneWidget);
      await tap(tester, 'font-button');
      // A lista ocupa o lugar das teclas.
      expect(find.byKey(const Key('letter-0')), findsNothing);
      for (final f in pojFonts) {
        expect(find.byKey(Key('font-${f.name}')), findsOneWidget);
      }
      await tap(tester, 'font-Noto Sans');
      expect(find.byKey(const Key('letter-0')), findsOneWidget);
      expect(find.text('Noto Sans'), findsOneWidget);
      expect((await FontController.load()).value.name, 'Noto Sans');
    });

    testWidgets('fonte antiga digita o código dela', (tester) async {
      await pumpGrid(tester, font: await fontAt('Taiwanese Serif'));
      await tap(tester, 'tone-4');
      await tap(tester, 'letter-0');
      await tap(tester, 'letter-4');
      await tap(tester, 'tone-0');
      await tap(tester, 'letter-0');
      expect(typer.typed, ['ã', '¬', 'á']);
    });

    testWidgets('fonte antiga desativa o tom 9 e o til', (tester) async {
      final font = await fontAt('Cambria');
      await pumpGrid(tester, font: font);
      await tap(tester, 'tone-5');
      await font.select(pojFonts.last); // Taiwanese Serif
      await tester.pump();
      // O tom 9 estava armado: solta, e não arma de novo.
      await tap(tester, 'tone-5');
      await tap(tester, 'tone-6');
      await tap(tester, 'letter-0');
      expect(typer.typed, ['a']);
    });
  });

  testWidgets('sete acentos e uma linha de letras com o ⁿ', (tester) async {
    await pumpGrid(tester);
    for (var c = 0; c < 7; c++) {
      expect(find.byKey(Key('tone-$c')), findsOneWidget);
    }
    expect(find.byKey(const Key('nasal')), findsOneWidget);
    expect(find.text('ˇ'), findsNothing); // sinais são desenhados, não texto
  });
}
