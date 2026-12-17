import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:old_world_companion/screens/victory_screen.dart';

void main() {
  testWidgets('suma puntos de forma independiente y permite deshacerlos', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: VictoryScreen()));

    await tester.tap(find.byKey(const Key('add-10-player-0')));
    await tester.tap(find.byKey(const Key('add-25-player-0')));
    await tester.tap(find.byKey(const Key('add-50-player-1')));
    await tester.pump();

    expect(find.text('35'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);

    await tester.tap(find.byKey(const Key('undo-player-0')));
    await tester.pump();
    expect(find.text('10'), findsOneWidget);
    expect(find.text('50'), findsOneWidget);

    await tester.tap(find.byKey(const Key('undo-player-0')));
    await tester.pump();
    expect(
      tester.widget<Text>(find.byKey(const Key('victory-score-player-0'))).data,
      '0',
    );
    expect(
      tester.widget<Text>(find.byKey(const Key('victory-score-player-1'))).data,
      '50',
    );
  });

  testWidgets(
    'personalizado acepta enteros positivos y reiniciar limpia historial',
    (tester) async {
      await tester.pumpWidget(const MaterialApp(home: VictoryScreen()));

      await tester.tap(find.byKey(const Key('custom-player-0')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-custom-amount-player-0')));
      await tester.pump();
      expect(find.text('Introduce un entero positivo.'), findsOneWidget);

      await tester.enterText(
        find.byKey(const Key('custom-amount-input-player-0')),
        '125',
      );
      await tester.tap(find.byKey(const Key('confirm-custom-amount-player-0')));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<Text>(find.byKey(const Key('victory-score-player-0')))
            .data,
        '125',
      );

      await tester.tap(find.byKey(const Key('add-25-player-0')));
      await tester.pump();
      await tester.tap(find.byKey(const Key('reset-player-0')));
      await tester.pump();

      expect(
        tester
            .widget<Text>(find.byKey(const Key('victory-score-player-0')))
            .data,
        '0',
      );
      expect(
        tester
            .widget<OutlinedButton>(find.byKey(const Key('undo-player-0')))
            .onPressed,
        isNull,
      );
      expect(
        tester
            .widget<Text>(find.byKey(const Key('victory-score-player-1')))
            .data,
        '0',
      );
    },
  );
}
