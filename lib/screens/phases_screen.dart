import 'package:flutter/material.dart';

import '../widgets/base_screen.dart';
import 'phases_session.dart';

class PhasesScreen extends StatelessWidget {
  const PhasesScreen({super.key, required this.session});

  final PhasesSession session;

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'Fases',
      child: AnimatedBuilder(
        animation: session,
        builder: (context, _) => _PhasesContent(session: session),
      ),
    );
  }
}

class _PhasesContent extends StatelessWidget {
  const _PhasesContent({required this.session});

  final PhasesSession session;

  int get _visiblePhaseIndex => session.mode == PhasesMode.plan
      ? session.planPhaseIndex
      : session.activeGamePhaseIndex;

  @override
  Widget build(BuildContext context) {
    final phase = gamePhases[_visiblePhaseIndex];
    final isGameMode = session.mode == PhasesMode.game;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<PhasesMode>(
          key: const Key('phases-mode-selector'),
          segments: const [
            ButtonSegment(
              value: PhasesMode.plan,
              label: Text('Modo plan'),
              icon: Icon(Icons.map_outlined),
            ),
            ButtonSegment(
              value: PhasesMode.game,
              label: Text('Modo juego'),
              icon: Icon(Icons.play_arrow),
            ),
          ],
          selected: {session.mode},
          onSelectionChanged: (selection) => session.setMode(selection.single),
        ),
        const SizedBox(height: 16),
        Text(
          'Turno ${session.turnNumber}',
          key: const Key('turn-number'),
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 12),
        _PhaseSelector(session: session),
        const SizedBox(height: 20),
        Text(
          '${phase.name} · ${phase.englishName}',
          key: Key('phase-title-${phase.id}'),
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        if (isGameMode) ...[
          const SizedBox(height: 8),
          Text(
            'Completadas: ${session.completedCount(_visiblePhaseIndex)}'
            '/${session.taskCountForActiveGamePhase}',
            key: const Key('phase-progress'),
          ),
        ],
        const SizedBox(height: 8),
        for (final subphase in phase.subphases)
          _SubphaseSection(
            session: session,
            phase: phase,
            subphase: subphase,
            phaseIndex: _visiblePhaseIndex,
          ),
        if (phase.requiresUnitActivation && isGameMode) ...[
          const SizedBox(height: 12),
          CheckboxListTile(
            key: Key('units-activated-${phase.id}'),
            contentPadding: EdgeInsets.zero,
            title: const Text('¿He activado todas mis unidades?'),
            value: session.areUnitsActivated(_visiblePhaseIndex),
            onChanged: (value) =>
                session.setUnitsActivated(_visiblePhaseIndex, value == true),
          ),
        ],
        if (isGameMode)
          _GameReminders(session: session, phase: phase)
        else ...[
          _PlanReminders(session: session, phase: phase),
          const SizedBox(height: 12),
          FilledButton.icon(
            key: const Key('add-phase-reminder'),
            onPressed: () => _addReminder(context, session, phase),
            icon: const Icon(Icons.add),
            label: const Text('Nuevo recordatorio'),
          ),
        ],
        const SizedBox(height: 20),
        _PhaseNavigation(session: session, phaseIndex: _visiblePhaseIndex),
      ],
    );
  }

  Future<void> _addReminder(
    BuildContext context,
    PhasesSession session,
    GamePhase phase,
  ) async {
    final reminder = await showDialog<_ReminderDraft>(
      context: context,
      builder: (_) => _ReminderDialog(phase: phase),
    );
    if (reminder == null) return;
    session.addReminder(
      phaseId: phase.id,
      text: reminder.text,
      subphaseId: reminder.subphaseId,
    );
  }
}

class _PhaseSelector extends StatelessWidget {
  const _PhaseSelector({required this.session});

  final PhasesSession session;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (var index = 0; index < gamePhases.length; index++)
          ChoiceChip(
            key: Key('phase-chip-${gamePhases[index].id}'),
            label: Text('${index + 1}. ${gamePhases[index].name}'),
            selected: session.mode == PhasesMode.plan
                ? session.planPhaseIndex == index
                : session.activeGamePhaseIndex == index,
            onSelected: session.mode == PhasesMode.plan
                ? (_) => session.selectPlanPhase(index)
                : index < session.activeGamePhaseIndex
                ? (_) => session.selectPreviousGamePhase(index)
                : null,
          ),
      ],
    );
  }
}

class _SubphaseSection extends StatelessWidget {
  const _SubphaseSection({
    required this.session,
    required this.phase,
    required this.subphase,
    required this.phaseIndex,
  });

  final PhasesSession session;
  final GamePhase phase;
  final GameSubphase subphase;
  final int phaseIndex;

  @override
  Widget build(BuildContext context) {
    final isGameMode = session.mode == PhasesMode.game;
    final reminders = session
        .remindersForPhase(phase.id)
        .where((reminder) => reminder.subphaseId == subphase.id)
        .toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        if (isGameMode && !phase.requiresUnitActivation)
          CheckboxListTile(
            key: Key('subphase-${phase.id}-${subphase.id}'),
            contentPadding: EdgeInsets.zero,
            title: Text(subphase.name),
            subtitle: Text(subphase.englishName),
            value: session.isSubphaseComplete(phaseIndex, subphase.id),
            onChanged: (value) => session.setSubphaseComplete(
              phaseIndex,
              subphase.id,
              value == true,
            ),
          )
        else
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(
              subphase.name,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            subtitle: Text(subphase.englishName),
          ),
        for (final step in subphase.steps)
          Padding(
            padding: const EdgeInsets.only(left: 12, bottom: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('• '),
                Expanded(child: Text(step)),
              ],
            ),
          ),
        for (final reminder in reminders)
          _ReminderTile(
            key: Key('reminder-${reminder.id}'),
            reminder: reminder,
          ),
      ],
    );
  }
}

class _PlanReminders extends StatelessWidget {
  const _PlanReminders({required this.session, required this.phase});

  final PhasesSession session;
  final GamePhase phase;

  @override
  Widget build(BuildContext context) {
    final reminders = session
        .remindersForPhase(phase.id)
        .where((reminder) => reminder.subphaseId == null)
        .toList();
    if (reminders.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Text('Recordatorios', style: Theme.of(context).textTheme.titleMedium),
        for (final reminder in reminders)
          _ReminderTile(
            key: Key('reminder-${reminder.id}'),
            reminder: reminder,
          ),
      ],
    );
  }
}

class _GameReminders extends StatelessWidget {
  const _GameReminders({required this.session, required this.phase});

  final PhasesSession session;
  final GamePhase phase;

  @override
  Widget build(BuildContext context) {
    final reminders = session
        .remindersForPhase(phase.id)
        .where((reminder) => reminder.subphaseId == null)
        .toList();
    if (reminders.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Divider(),
        Text('Recordatorios', style: Theme.of(context).textTheme.titleMedium),
        for (final reminder in reminders)
          _ReminderTile(
            key: Key('reminder-${reminder.id}'),
            reminder: reminder,
          ),
      ],
    );
  }
}

class _ReminderTile extends StatelessWidget {
  const _ReminderTile({super.key, required this.reminder});

  final PhaseReminder reminder;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      dense: true,
      leading: const Icon(Icons.notifications_none),
      title: Text(reminder.text),
      subtitle: reminder.subphaseId == null
          ? null
          : const Text('Recordatorio · no bloquea la fase'),
    );
  }
}

class _PhaseNavigation extends StatelessWidget {
  const _PhaseNavigation({required this.session, required this.phaseIndex});

  final PhasesSession session;
  final int phaseIndex;

  @override
  Widget build(BuildContext context) {
    final isGameMode = session.mode == PhasesMode.game;
    final isLastPhase = phaseIndex == gamePhases.length - 1;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const Key('previous-phase'),
            onPressed: isGameMode
                ? phaseIndex > 0
                      ? () => session.selectPreviousGamePhase(phaseIndex - 1)
                      : null
                : phaseIndex > 0
                ? () => session.selectPlanPhase(phaseIndex - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
            label: const Text('Fase anterior'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: FilledButton.icon(
            key: const Key('next-phase'),
            onPressed: isGameMode
                ? () => _advanceGame(context, isLastPhase)
                : phaseIndex < gamePhases.length - 1
                ? () => session.selectPlanPhase(phaseIndex + 1)
                : null,
            icon: Icon(
              isLastPhase && isGameMode
                  ? Icons.flag_outlined
                  : Icons.chevron_right,
            ),
            label: Text(
              isLastPhase && isGameMode ? 'Fin de turno' : 'Siguiente fase',
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _advanceGame(BuildContext context, bool isLastPhase) async {
    if (!session.isPhaseComplete(phaseIndex)) {
      final shouldContinue = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Quedan tareas sin marcar'),
          content: const Text(
            'Aún quedan tareas sin marcar en esta fase. '
            '¿Deseas continuar a pesar de ello?',
          ),
          actions: [
            TextButton(
              key: const Key('stay-in-phase'),
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Volver a la fase'),
            ),
            FilledButton(
              key: const Key('continue-incomplete-phase'),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Continuar'),
            ),
          ],
        ),
      );
      if (shouldContinue != true || !context.mounted) return;
    }

    if (isLastPhase) {
      await _showEndTurnDialog(context);
    } else {
      session.advanceToNextGamePhase();
    }
  }

  Future<void> _showEndTurnDialog(BuildContext context) async {
    final choice = await showDialog<_EndTurnChoice>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Fin de la fase Combate'),
        content: const Text(
          '¿Vas a iniciar un nuevo turno o ha terminado la partida?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Seguir en Combate'),
          ),
          OutlinedButton(
            key: const Key('finish-game'),
            onPressed: () =>
                Navigator.of(dialogContext).pop(_EndTurnChoice.gameFinished),
            child: const Text('Partida finalizada'),
          ),
          FilledButton(
            key: const Key('start-next-turn'),
            onPressed: () =>
                Navigator.of(dialogContext).pop(_EndTurnChoice.nextTurn),
            child: const Text('Iniciar siguiente turno'),
          ),
        ],
      ),
    );
    if (!context.mounted) return;
    switch (choice) {
      case _EndTurnChoice.nextTurn:
        session.startNextTurn();
      case _EndTurnChoice.gameFinished:
        session.finishGame();
      case null:
        return;
    }
  }
}

enum _EndTurnChoice { nextTurn, gameFinished }

class _ReminderDraft {
  const _ReminderDraft({required this.text, required this.subphaseId});

  final String text;
  final String? subphaseId;
}

class _ReminderDialog extends StatefulWidget {
  const _ReminderDialog({required this.phase});

  final GamePhase phase;

  @override
  State<_ReminderDialog> createState() => _ReminderDialogState();
}

class _ReminderDialogState extends State<_ReminderDialog> {
  final _formKey = GlobalKey<FormState>();
  final _textController = TextEditingController();
  String _selectedSubphaseId = '';

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Nuevo recordatorio'),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              key: const Key('reminder-text'),
              controller: _textController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(labelText: 'Recordatorio'),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Escribe un recordatorio.'
                  : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              key: const Key('reminder-subphase'),
              initialValue: _selectedSubphaseId,
              decoration: const InputDecoration(labelText: 'Subfase'),
              items: [
                const DropdownMenuItem(value: '', child: Text('Sin subfase')),
                for (final subphase in widget.phase.subphases)
                  DropdownMenuItem(
                    value: subphase.id,
                    child: Text(subphase.name),
                  ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedSubphaseId = value);
                }
              },
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('save-reminder'),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(
              _ReminderDraft(
                text: _textController.text.trim(),
                subphaseId: _selectedSubphaseId.isEmpty
                    ? null
                    : _selectedSubphaseId,
              ),
            );
          },
          child: const Text('Guardar recordatorio'),
        ),
      ],
    );
  }
}
