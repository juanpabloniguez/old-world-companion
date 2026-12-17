# Decisiones del proyecto

## Decididas

- El nombre provisional del proyecto es **Old World Companion**.
- La aplicación será Android y se desarrollará con Flutter y Dart.
- La persistencia será local mediante SQLite.
- El MVP funcionará sin conexión, sin cuentas, servidor, API propia ni sincronización en la nube.
- La aplicación tendrá cinco áreas principales: resultado de combate, puntos de victoria, impactos y heridas, magos y hechizos, y fases/recordatorios.
- Las partidas guardadas forman parte del MVP. El diseño prevalece sobre la propuesta cuando se contradicen.
- Se evitará reproducir textos extensos o contenido protegido del reglamento.
- Se mantendrá una separación básica entre interfaz, lógica de negocio y acceso a datos.
- El identificador Android será `com.juanpabloniguez.oldworldcompanion`.
- Se fija Android Gradle Plugin en 9.1.1 y Gradle Wrapper en 9.5.0 para cumplir los mínimos requeridos por Flutter.
- El proyecto base se generó con Flutter estable 3.47.8 en `C:\src\flutter`; el SDK de Android está disponible para las pruebas.
- Se usará `sqflite` para acceder a SQLite desde Flutter.
- La primera estructura de interfaz seguirá `Pantallas.md`: menú con seis destinos, navegación interior con retorno al menú y cinco apariencias (`Reikland`, `Middenland`, `Stirland`, `Nuln` y `Talabecland`).
- La implementación visual inicial usará los colores semánticos definidos en `Pantallas.md`; Reikland será la apariencia inicial y el idioma disponible será español.
- La interfaz se organizará en `lib/screens/` para las pantallas, `lib/theme/` para apariencias y estilos, `lib/widgets/` para componentes reutilizables y `lib/app.dart` para la configuración raíz de Flutter; `lib/main.dart` contendrá únicamente el arranque de la aplicación.
- En la calculadora de Herir, si la F atacante iguala la R defensora, la tirada objetivo será 4+; con un punto más será 3+ y con más de un punto será 2+.
- En la calculadora de Herir, cada punto de diferencia desfavorable suma 1 a 4+ hasta 6+; con una diferencia de 6 o más la herida es imposible.
- En Impactar se podrá elegir entre Combate y Disparo; los modificadores de Disparo se aplicarán solo a la primera tirada cuando la BS sea 6 o superior.
- Las tiradas objetivo de Impactar y Herir nunca podrán ser inferiores a 2+.
- La selección Combate/Disparo se mostrará en la parte inferior de Impactar mediante botones separados.
- Los modificadores adicionales de Disparo se controlarán con botones `+1` y `-1`; `Reiniciar` eliminará todos los modificadores.
- En Resultados de Combate, Estandarte, Estandarte de Batalla, Formación Cerrada e Infantería Concentrada son bonos únicos con checkbox; Heridas sin Salvar, Bono por Filas y Otros son acumulables y aparecen debajo.
- El botón Reiniciar de Resultados de Combate devuelve a cero todos los bonos de ambos bandos.
- Un empate se mostrará como `Empate` y no calculará Liderazgo.
- Los rangos de Liderazgo se mostrarán como Cede Terreno (`tirada + diferencia ≤ Liderazgo`), Retirada en Buen Orden (supera ese límite sin superar el Liderazgo) y Huida (tirada natural superior al Liderazgo), siempre limitados a resultados naturales entre 2 y 12.
- Un mago puede conocer uno o varios saberes y seleccionar conjuros de cada saber conocido.
- El catálogo de magos usa IDs estables para facciones, saberes y conjuros; Enanos queda excluido del catálogo de facciones por indicación del usuario.
- Gran Catay accede a Magia de Batalla, Elementalismo, Ilusionismo y Alta Magia; Coronas Renegadas accede a Magia de Batalla, Demonología, Magia Oscura, Elementalismo, Ilusionismo y Nigromancia.
- La base SQLite pasa a versión 2 con tablas normalizadas para facciones, saberes, conjuros, accesos, magos, saberes conocidos y conjuros seleccionados; las claves foráneas mantienen la consistencia.
- Los nombres ingleses de conjuros son canónicos. Las traducciones españolas dudosas se dejan vacías y la interfaz debe usar el inglés como fallback hasta verificarlas.
- La ficha de mago permite seleccionar varios saberes disponibles para su facción y marca individualmente los conjuros elegidos; al editar, se restauran las elecciones guardadas y no se restringen por nivel.
- En Puntos de Victoria, las cantidades personalizadas deben ser enteros positivos. Deshacer y reiniciar operan por separado en cada jugador; reiniciar también elimina el historial de deshacer de ese jugador.
- En Fases, Estrategia y Movimiento requieren marcar cada subfase; los pasos descriptivos no tienen casillas. Disparo y Combate usan una única casilla para recordar la activación de todas las unidades.
- Los recordatorios de Plan se consultan también en Juego, pero no tienen casilla ni bloquean el avance. Se pueden asociar opcionalmente a una subfase.
- Juego conserva su fase activa y progreso al cambiar de modo; permite volver a fases anteriores para consultar y corregir. Avanzar con tareas pendientes requiere confirmar en una advertencia.
- Al avanzar desde Combate se pregunta si iniciar otro turno o terminar la partida. El turno siguiente incrementa el contador; finalizar vuelve a Turno 1. Ambas opciones limpian el progreso y conservan los recordatorios.
- El progreso de Fases y sus recordatorios se guardan en memoria durante la ejecución de la aplicación y se pierden al cerrarla; no se añade persistencia SQLite en este paso.

## Pendientes

- La propuesta indica que el gestor de partidas queda fuera del MVP, pero el diseño lo incluye dentro de «Fases, recordatorios y partidas guardadas». Se adopta el diseño, pero conviene confirmar y documentar esta decisión con el tutor si procede.
- No se han especificado las fórmulas, límites y casos especiales exactos del resto de calculadoras.
- No se han definido los valores predeterminados de puntos de victoria.
- Queda pendiente validar reglamentariamente los nombres y los pasos descriptivos de las subfases.
- Queda pendiente verificar las traducciones españolas dudosas de los nombres de conjuros antes de incorporarlas al catálogo.
- No se han detallado las pantallas, componentes visuales, navegación final ni criterios de accesibilidad.
- No se ha definido la estrategia concreta de pruebas automatizadas y manuales.
- No se han fijado versiones de Flutter, Dart, Android SDK ni versión mínima de Android.
- No se ha concretado el formato de la fecha de las partidas ni si se podrá editar o eliminar información guardada.
- No se han definido las licencias concretas de las dependencias ni el contenido propio que se utilizará para los datos de referencia.
- La lógica y la interfaz de Impactar/Herir, incluyendo Combate y Disparo, los resultados de combate, el contador de Puntos de Victoria y el seguimiento de fases están implementados y probados. Fases tiene modos Plan/Juego, recordatorios en memoria, seguimiento por subfase o activación de unidades, advertencia al avanzar incompleto y ciclo de turnos. La base de datos v2, el catálogo inicial y el CRUD de magos con saberes y conjuros están conectados y cubiertos con pruebas de widget. La lógica del resto de calculadoras, la persistencia de preferencias, la persistencia de progreso tras cerrar la app y la edición/borrado de recordatorios se incorporarán en pasos posteriores.
