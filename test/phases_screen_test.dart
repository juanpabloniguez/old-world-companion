import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:old_world_companion/app.dart';
import 'package:old_world_companion/screens/phases_screen.dart';
import 'package:old_world_companion/screens/phases_session.dart';

void main() {
  testWidgets('Plan permite añadir recordatorios consultables en Juego', (
    tester,
  ) async {
    final session = PhasesSession();
    addTearDown(session.dispose);
    await tester.pumpWidget(MaterialApp(home: PhasesScreen(session: session)));

    final addReminderButton = find.byKey(const Key('add-phase-reminder'));
    await tester.ensureVisible(addReminderButton);
    await tester.tap(addReminderButton);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('reminder-text')),
      'Revisar efectos activos',
    );
    final subphaseDropdown = find.byKey(const Key('reminder-subphase'));
    await tester.ensureVisible(subphaseDropdown);
    await tester.tap(subphaseDropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mando').last);
    await tester.pumpAndSettle();
    final saveReminderButton = find.byKey(const Key('save-reminder'));
    await tester.ensureVisible(saveReminderButton);
    await tester.tap(saveReminderButton);
    await tester.pumpAndSettle();

    expect(session.reminders, hasLength(1));
    expect(session.reminders.single.phaseId, 'strategy');
    expect(session.reminders.single.subphaseId, 'command');
    expect(find.text('Revisar efectos activos'), findsOneWidget);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, 1000));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modo juego'));
    await tester.pumpAndSettle();

    expect(find.byType(CheckboxListTile), findsNWidgets(4));
    expect(find.text('Revisar efectos activos'), findsOneWidget);
    expect(find.byKey(const Key('add-phase-reminder')), findsNothing);
    expect(session.isPhaseComplete(0), isFalse);
  });

  testWidgets('Juego advierte al avanzar incompleto y no al completar fase', (
    tester,
  ) async {
    final session = PhasesSession()..setMode(PhasesMode.game);
    addTearDown(session.dispose);
    await tester.pumpWidget(MaterialApp(home: PhasesScreen(session: session)));

    for (final subphase in gamePhases.first.subphases.take(3)) {
      final checkbox = find.byKey(Key('subphase-strategy-${subphase.id}'));
      await tester.ensureVisible(checkbox);
      await tester.tap(checkbox);
      await tester.pump();
    }
    final nextButton = find.byKey(const Key('next-phase'));
    await tester.ensureVisible(nextButton);
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(find.text('Quedan tareas sin marcar'), findsOneWidget);
    await tester.tap(find.byKey(const Key('stay-in-phase')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('phase-title-strategy')), findsOneWidget);

    final lastSubphase = gamePhases.first.subphases.last;
    final lastCheckbox = find.byKey(
      Key('subphase-strategy-${lastSubphase.id}'),
    );
    await tester.ensureVisible(lastCheckbox);
    await tester.tap(lastCheckbox);
    await tester.pump();
    expect(session.isPhaseComplete(0), isTrue);

    await tester.ensureVisible(nextButton);
    await tester.tap(nextButton);
    await tester.pumpAndSettle();
    expect(find.text('Quedan tareas sin marcar'), findsNothing);
    expect(find.byKey(const Key('phase-title-movement')), findsOneWidget);
  });

  testWidgets('Disparo y Combate usan una sola casilla de activación', (
    tester,
  ) async {
    final session = PhasesSession()..setMode(PhasesMode.game);
    for (var phaseIndex = 0; phaseIndex < 2; phaseIndex++) {
      for (final subphase in gamePhases[phaseIndex].subphases) {
        session.setSubphaseComplete(phaseIndex, subphase.id, true);
      }
      session.advanceToNextGamePhase();
    }
    addTearDown(session.dispose);
    await tester.pumpWidget(MaterialApp(home: PhasesScreen(session: session)));

    expect(find.byType(CheckboxListTile), findsOneWidget);
    expect(find.byKey(const Key('units-activated-shooting')), findsOneWidget);
    expect(find.text('¿He activado todas mis unidades?'), findsOneWidget);

    final activateUnits = find.byKey(const Key('units-activated-shooting'));
    await tester.ensureVisible(activateUnits);
    await tester.tap(activateUnits);
    await tester.pumpAndSettle();
    expect(session.isPhaseComplete(2), isTrue);
    final nextButton = find.byKey(const Key('next-phase'));
    await tester.ensureVisible(nextButton);
    await tester.tap(nextButton);
    await tester.pumpAndSettle();

    expect(find.byType(CheckboxListTile), findsOneWidget);
    expect(find.byKey(const Key('units-activated-combat')), findsOneWidget);
  });

  testWidgets('fin de combate permite empezar turno o cerrar partida', (
    tester,
  ) async {
    final session = PhasesSession()..setMode(PhasesMode.game);
    session.addReminder(phaseId: 'strategy', text: 'Recordatorio permanente');
    _advanceSessionToCombat(session);
    session.setUnitsActivated(3, true);
    addTearDown(session.dispose);
    await tester.pumpWidget(MaterialApp(home: PhasesScreen(session: session)));

    final nextButton = find.byKey(const Key('next-phase'));
    await tester.ensureVisible(nextButton);
    await tester.tap(nextButton);
    await tester.pumpAndSettle();
    expect(
      find.text('¿Vas a iniciar un nuevo turno o ha terminado la partida?'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('start-next-turn')));
    await tester.pumpAndSettle();

    expect(session.turnNumber, 2);
    expect(session.activeGamePhaseIndex, 0);
    expect(session.completedCount(0), 0);
    expect(session.reminders, hasLength(1));

    _advanceSessionToCombat(session);
    session.setUnitsActivated(3, true);
    await tester.pumpAndSettle();
    await tester.ensureVisible(nextButton);
    await tester.tap(nextButton);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('finish-game')));
    await tester.pumpAndSettle();

    expect(session.turnNumber, 1);
    expect(session.activeGamePhaseIndex, 0);
    expect(session.completedCount(3), 0);
    expect(session.reminders, hasLength(1));
  });

  testWidgets('el progreso sobrevive al volver al menú y reabrir Fases', (
    tester,
  ) async {
    await tester.pumpWidget(const OldWorldCompanionApp());
    final phasesMenuItem = find.text('Fases');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pumpAndSettle();
    await tester.ensureVisible(phasesMenuItem);
    await tester.tap(phasesMenuItem);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Modo juego'));
    await tester.pumpAndSettle();
    final firstCheckbox = find.byKey(
      const Key('subphase-strategy-start_of_turn'),
    );
    await tester.ensureVisible(firstCheckbox);
    await tester.tap(firstCheckbox);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Menú'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(phasesMenuItem);
    await tester.tap(phasesMenuItem);
    await tester.pumpAndSettle();

    expect(find.text('Modo juego'), findsOneWidget);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.byKey(const Key('subphase-strategy-start_of_turn')),
          )
          .value,
      isTrue,
    );
  });
}

void _advanceSessionToCombat(PhasesSession session) {
  for (var phaseIndex = 0; phaseIndex < 3; phaseIndex++) {
    final phase = gamePhases[phaseIndex];
    if (phase.requiresUnitActivation) {
      session.setUnitsActivated(phaseIndex, true);
    } else {
      for (final subphase in phase.subphases) {
        session.setSubphaseComplete(phaseIndex, subphase.id, true);
      }
    }
    session.advanceToNextGamePhase();
  }
}
