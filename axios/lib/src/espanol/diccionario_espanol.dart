import '../datos/repositorio_espanol.dart';

/// Búsquedas rápidas en el vocabulario español ya cargado en memoria.
/// Una misma forma puede tener varias categorías ("el" artículo / pronombre,
/// "los" artículo / clítico, "tu" pronombre / posesivo).
class DiccionarioEspanol {
  final Map<String, List<PalabraEs>> _porForma = {};

  DiccionarioEspanol(List<PalabraEs> palabras) {
    for (final p in palabras) {
      _porForma.putIfAbsent(p.forma, () => []).add(p);
    }
  }

  /// La entrada de [forma] con esa [categoria], o null.
  /// Ej.: como('el', 'articulo') → la entrada de artículo.
  PalabraEs? como(String forma, String categoria) =>
      _porForma[forma]?.where((p) => p.categoria == categoria).firstOrNull;

  /// Todas las formas conocidas (para el corrector).
  Set<String> get formas => _porForma.keys.toSet();

  /// Los verbos en infinitivo (para la morfología).
  Iterable<PalabraEs> verbos() =>
      _porForma.values.expand((l) => l).where((p) => p.categoria == 'verbo');

  /// Todas las entradas de una forma.
  List<PalabraEs> entradas(String forma) => _porForma[forma] ?? const [];
}
