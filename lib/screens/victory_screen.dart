import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../widgets/base_screen.dart';

class VictoryScreen extends StatefulWidget {
  const VictoryScreen({super.key});

  @override
  State<VictoryScreen> createState() => _VictoryScreenState();
}

class _VictoryScreenState extends State<VictoryScreen> {
  final List<int> _scores = [0, 0];
  final List<List<int>> _scoreHistory = [[], []];

  void _addPoints(int playerIndex, int amount) {
    setState(() {
      _scoreHistory[playerIndex].add(_scores[playerIndex]);
      _scores[playerIndex] += amount;
    });
  }

  void _undoLastAddition(int playerIndex) {
    if (_scoreHistory[playerIndex].isEmpty) return;
    setState(() {
      _scores[playerIndex] = _scoreHistory[playerIndex].removeLast();
    });
  }

  void _resetScore(int playerIndex) {
    setState(() {
      _scores[playerIndex] = 0;
      _scoreHistory[playerIndex].clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BaseScreen(
      title: 'Puntos de Victoria',
      child: Column(
        children: [
          for (var playerIndex = 0; playerIndex < 2; playerIndex++) ...[
            if (playerIndex > 0) const SizedBox(height: 16),
            _PlayerCard(
              playerIndex: playerIndex,
              name: 'Jugador ${playerIndex + 1}',
              score: _scores[playerIndex],
              canUndo: _scoreHistory[playerIndex].isNotEmpty,
              onAdd: (amount) => _addPoints(playerIndex, amount),
              onUndo: () => _undoLastAddition(playerIndex),
              onReset: () => _resetScore(playerIndex),
            ),
          ],
        ],
      ),
    );
  }
}

class _PlayerCard extends StatelessWidget {
  const _PlayerCard({
    required this.playerIndex,
    required this.name,
    required this.score,
    required this.canUndo,
    required this.onAdd,
    required this.onUndo,
    required this.onReset,
  });

  final int playerIndex;
  final String name;
  final int score;
  final bool canUndo;
  final ValueChanged<int> onAdd;
  final VoidCallback onUndo;
  final VoidCallback onReset;

  Future<void> _addCustomAmount(BuildContext context) async {
    final amount = await showDialog<int>(
      context: context,
      builder: (_) => _CustomAmountDialog(name: name, playerIndex: playerIndex),
    );
    if (amount != null) onAdd(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(name, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(
              '$score',
              key: Key('victory-score-player-$playerIndex'),
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final amount in [10, 25, 50, 100, 250])
                  OutlinedButton(
                    key: Key('add-$amount-player-$playerIndex'),
                    onPressed: () => onAdd(amount),
                    child: Text('+$amount'),
                  ),
                OutlinedButton(
                  key: Key('custom-player-$playerIndex'),
                  onPressed: () => _addCustomAmount(context),
                  child: const Text('Personalizado'),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: [
                OutlinedButton.icon(
                  key: Key('undo-player-$playerIndex'),
                  onPressed: canUndo ? onUndo : null,
                  icon: const Icon(Icons.undo),
                  label: const Text('Deshacer'),
                ),
                OutlinedButton.icon(
                  key: Key('reset-player-$playerIndex'),
                  onPressed: score > 0 ? onReset : null,
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reiniciar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CustomAmountDialog extends StatefulWidget {
  const _CustomAmountDialog({required this.name, required this.playerIndex});

  final String name;
  final int playerIndex;

  @override
  State<_CustomAmountDialog> createState() => _CustomAmountDialogState();
}

class _CustomAmountDialogState extends State<_CustomAmountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text('Puntos para ${widget.name}'),
      content: Form(
        key: _formKey,
        child: TextFormField(
          key: Key('custom-amount-input-player-${widget.playerIndex}'),
          controller: _controller,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: const InputDecoration(labelText: 'Cantidad'),
          validator: (value) {
            final parsed = int.tryParse(value ?? '');
            return parsed == null || parsed <= 0
                ? 'Introduce un entero positivo.'
                : null;
          },
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: Key('confirm-custom-amount-player-${widget.playerIndex}'),
          onPressed: () {
            if (!_formKey.currentState!.validate()) return;
            Navigator.of(context).pop(int.parse(_controller.text));
          },
          child: const Text('Añadir'),
        ),
      ],
    );
  }
}
