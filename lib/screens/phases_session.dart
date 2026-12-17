import 'package:flutter/foundation.dart';

class GameSubphase {
  const GameSubphase({
    required this.id,
    required this.name,
    required this.englishName,
    required this.steps,
  });

  final String id;
  final String name;
  final String englishName;
  final List<String> steps;
}

class GamePhase {
  const GamePhase({
    required this.id,
    required this.name,
    required this.englishName,
    required this.subphases,
    this.requiresUnitActivation = false,
  });

  final String id;
  final String name;
  final String englishName;
  final List<GameSubphase> subphases;
  final bool requiresUnitActivation;
}

const gamePhases = [
  GamePhase(
    id: 'strategy',
    name: 'Estrategia',
    englishName: 'Strategy Phase',
    subphases: [
      GameSubphase(
        id: 'start_of_turn',
        name: 'Inicio de turno',
        englishName: 'Start of Turn',
        steps: [
          'Acciones y habilidades que se activan al inicio del turno.',
          'Pruebas de características especiales.',
          'Comprobaciones de objetivos del escenario, si corresponde.',
        ],
      ),
      GameSubphase(
        id: 'command',
        name: 'Mando',
        englishName: 'Command',
        steps: [
          'Habilidades especiales de personajes.',
          'Objetos mágicos y habilidades que se activan en esta subfase.',
          'Efectos de mando que deban resolverse aquí.',
        ],
      ),
      GameSubphase(
        id: 'conjuration',
        name: 'Conjuración',
        englishName: 'Conjuration',
        steps: [
          'Hechizos de tipo Enchantment.',
          'Hechizos de tipo Hex.',
          'Dispersar conjuros enemigos que permanezcan en juego.',
        ],
      ),
      GameSubphase(
        id: 'rally_fleeing_troops',
        name: 'Reagrupar tropas en huida',
        englishName: 'Rally Fleeing Troops',
        steps: [
          'Intentar reagrupar unidades que están huyendo.',
          'Realizar pruebas de Liderazgo.',
          'Comprobar qué unidades continúan huyendo.',
        ],
      ),
    ],
  ),
  GamePhase(
    id: 'movement',
    name: 'Movimiento',
    englishName: 'Movement Phase',
    subphases: [
      GameSubphase(
        id: 'declare_charges',
        name: 'Declarar cargas y reacciones',
        englishName: 'Declare Charges & Charge Reactions',
        steps: [
          'Declarar las unidades que realizan una carga.',
          'Seleccionar los objetivos de las cargas.',
          'Resolver las reacciones: Hold, Stand & Shoot o Flee.',
        ],
      ),
      GameSubphase(
        id: 'charge_moves',
        name: 'Movimientos de carga',
        englishName: 'Charge Moves',
        steps: [
          'Calcular la distancia de carga y realizar los movimientos.',
          'Resolver cargas fallidas o contra unidades que huyen.',
          'Alinear las unidades que han cargado con sus objetivos.',
        ],
      ),
      GameSubphase(
        id: 'compulsory_moves',
        name: 'Movimientos obligatorios',
        englishName: 'Compulsory Moves',
        steps: [
          'Mover las unidades que continúan huyendo.',
          'Resolver los movimientos aleatorios.',
          'Realizar otros movimientos obligatorios por reglas especiales.',
        ],
      ),
      GameSubphase(
        id: 'remaining_moves',
        name: 'Resto de movimientos',
        englishName: 'Remaining Moves',
        steps: [
          'Movimiento normal de unidades y marchas.',
          'Maniobras: Wheel, Turn, Move Backwards y Move Sideways.',
          'Redress the Ranks, Reform y hechizos Conveyance.',
        ],
      ),
    ],
  ),
  GamePhase(
    id: 'shooting',
    name: 'Disparo',
    englishName: 'Shooting Phase',
    requiresUnitActivation: true,
    subphases: [
      GameSubphase(
        id: 'choose_unit_target',
        name: 'Seleccionar unidad y declarar objetivo',
        englishName: 'Choose Unit & Declare Target',
        steps: [
          'Seleccionar la unidad que va a disparar y elegir el objetivo.',
          'Comprobar alcance y línea de visión.',
          'Seleccionar las armas o ataques de disparo correspondientes.',
        ],
      ),
      GameSubphase(
        id: 'roll_to_hit',
        name: 'Tirada para impactar',
        englishName: 'Roll To Hit',
        steps: [
          'Calcular la tirada necesaria para impactar y aplicar modificadores.',
          'Realizar las tiradas de impacto.',
          'Resolver los disparos de máquinas de guerra.',
        ],
      ),
      GameSubphase(
        id: 'wound_and_saves',
        name: 'Tirada para herir y salvaciones',
        englishName: 'Roll To Wound & Make Armour Saves',
        steps: [
          'Realizar las tiradas para herir.',
          'Resolver las salvaciones por armadura.',
          'Resolver salvaciones especiales o de otro tipo cuando correspondan.',
        ],
      ),
      GameSubphase(
        id: 'remove_casualties_panic',
        name: 'Retirar bajas y realizar pruebas de pánico',
        englishName: 'Remove Casualties & Make Panic Tests',
        steps: [
          'Aplicar las heridas no salvadas y retirar las bajas.',
          'Comprobar si corresponde realizar pruebas de Pánico.',
          'Resolver las pruebas de Pánico.',
        ],
      ),
    ],
  ),
  GamePhase(
    id: 'combat',
    name: 'Combate',
    englishName: 'Combat Phase',
    requiresUnitActivation: true,
    subphases: [
      GameSubphase(
        id: 'choose_and_fight',
        name: 'Seleccionar y combatir',
        englishName: 'Choose & Fight Combat',
        steps: [
          'Elegir el combate y determinar qué miniaturas pueden combatir.',
          'Resolver hechizos Assailment y determinar el orden de iniciativa.',
          'Resolver impactos, heridas, salvaciones y retirar bajas.',
        ],
      ),
      GameSubphase(
        id: 'calculate_combat_result',
        name: 'Calcular resultado del combate',
        englishName: 'Calculate Combat Result',
        steps: [
          'Contabilizar heridas no salvadas y bonificaciones por filas.',
          'Añadir bonificaciones por estandartes.',
          'Añadir flanco, retaguardia y otros modificadores aplicables.',
          'Determinar el ganador del combate.',
        ],
      ),
      GameSubphase(
        id: 'break_test',
        name: 'Prueba de desmoralización',
        englishName: 'Break Test',
        steps: [
          'Realizar pruebas de desmoralización de las unidades perdedoras.',
          'Resolver Give Ground, Fall Back in Good Order o Flee.',
        ],
      ),
      GameSubphase(
        id: 'follow_up_pursuit',
        name: 'Persecución y avance',
        englishName: 'Follow Up & Pursuit',
        steps: [
          'Resolver Restrain & Reform.',
          'Seguir al enemigo (Follow Up) o perseguirlo (Pursuit).',
          'Resolver el arrollamiento (Overrun).',
        ],
      ),
    ],
  ),
];

enum PhasesMode { plan, game }

class PhaseReminder {
  const PhaseReminder({
    required this.id,
    required this.phaseId,
    required this.text,
    this.subphaseId,
  });

  final int id;
  final String phaseId;
  final String text;
  final String? subphaseId;
}

class _PhaseProgress {
  final Set<String> completedSubphases = {};
  bool unitsActivated = false;

  void reset() {
    completedSubphases.clear();
    unitsActivated = false;
  }
}

class PhasesSession extends ChangeNotifier {
  final List<_PhaseProgress> _progress = List.generate(
    gamePhases.length,
    (_) => _PhaseProgress(),
  );
  final List<PhaseReminder> _reminders = [];
  int _nextReminderId = 0;

  PhasesMode mode = PhasesMode.plan;
  int planPhaseIndex = 0;
  int activeGamePhaseIndex = 0;
  int turnNumber = 1;

  List<PhaseReminder> get reminders =>
      List<PhaseReminder>.unmodifiable(_reminders);

  void setMode(PhasesMode value) {
    if (mode == value) return;
    mode = value;
    notifyListeners();
  }

  void selectPlanPhase(int index) {
    _checkPhaseIndex(index);
    if (planPhaseIndex == index) return;
    planPhaseIndex = index;
    notifyListeners();
  }

  void selectPreviousGamePhase(int index) {
    _checkPhaseIndex(index);
    if (index > activeGamePhaseIndex || index == activeGamePhaseIndex) return;
    activeGamePhaseIndex = index;
    notifyListeners();
  }

  bool isSubphaseComplete(int phaseIndex, String subphaseId) =>
      _progress[phaseIndex].completedSubphases.contains(subphaseId);

  bool areUnitsActivated(int phaseIndex) =>
      _progress[phaseIndex].unitsActivated;

  int completedCount(int phaseIndex) {
    if (gamePhases[phaseIndex].requiresUnitActivation) {
      return areUnitsActivated(phaseIndex) ? 1 : 0;
    }
    return _progress[phaseIndex].completedSubphases.length;
  }

  int get taskCountForActiveGamePhase {
    final phase = gamePhases[activeGamePhaseIndex];
    return phase.requiresUnitActivation ? 1 : phase.subphases.length;
  }

  bool isPhaseComplete(int phaseIndex) {
    final phase = gamePhases[phaseIndex];
    if (phase.requiresUnitActivation) {
      return _progress[phaseIndex].unitsActivated;
    }
    return phase.subphases.isNotEmpty &&
        phase.subphases.every(
          (subphase) =>
              _progress[phaseIndex].completedSubphases.contains(subphase.id),
        );
  }

  void setSubphaseComplete(int phaseIndex, String subphaseId, bool complete) {
    final phase = _phaseAt(phaseIndex);
    if (phase.requiresUnitActivation ||
        !phase.subphases.any((subphase) => subphase.id == subphaseId)) {
      throw ArgumentError.value(subphaseId, 'subphaseId');
    }
    final completed = _progress[phaseIndex].completedSubphases;
    if (complete) {
      completed.add(subphaseId);
    } else {
      completed.remove(subphaseId);
    }
    notifyListeners();
  }

  void setUnitsActivated(int phaseIndex, bool activated) {
    if (!_phaseAt(phaseIndex).requiresUnitActivation) {
      throw ArgumentError.value(phaseIndex, 'phaseIndex');
    }
    _progress[phaseIndex].unitsActivated = activated;
    notifyListeners();
  }

  List<PhaseReminder> remindersForPhase(String phaseId) => _reminders
      .where((reminder) => reminder.phaseId == phaseId)
      .toList(growable: false);

  void addReminder({
    required String phaseId,
    required String text,
    String? subphaseId,
  }) {
    final phase = gamePhases.firstWhere((item) => item.id == phaseId);
    if (subphaseId != null &&
        !phase.subphases.any((subphase) => subphase.id == subphaseId)) {
      throw ArgumentError.value(subphaseId, 'subphaseId');
    }
    final trimmedText = text.trim();
    if (trimmedText.isEmpty) {
      throw ArgumentError.value(text, 'text');
    }
    _reminders.add(
      PhaseReminder(
        id: _nextReminderId++,
        phaseId: phaseId,
        text: trimmedText,
        subphaseId: subphaseId,
      ),
    );
    notifyListeners();
  }

  void advanceToNextGamePhase() {
    if (activeGamePhaseIndex < gamePhases.length - 1) {
      activeGamePhaseIndex++;
      notifyListeners();
    }
  }

  void startNextTurn() {
    turnNumber++;
    activeGamePhaseIndex = 0;
    _resetProgress();
    notifyListeners();
  }

  void finishGame() {
    turnNumber = 1;
    activeGamePhaseIndex = 0;
    planPhaseIndex = 0;
    _resetProgress();
    notifyListeners();
  }

  void _resetProgress() {
    for (final phaseProgress in _progress) {
      phaseProgress.reset();
    }
  }

  GamePhase _phaseAt(int index) {
    _checkPhaseIndex(index);
    return gamePhases[index];
  }

  void _checkPhaseIndex(int index) {
    if (index < 0 || index >= gamePhases.length) {
      throw RangeError.index(index, gamePhases, 'phaseIndex');
    }
  }
}
