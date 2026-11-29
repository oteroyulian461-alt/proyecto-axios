import '../datos/repositorio_espanol.dart';
import '../modelos/arbol.dart';

/// Resultado de analizar una forma verbal.
class AnalisisVerbal {
  final String forma;
  final String infinitivo;
  final int persona;
  final Numero numero;
  final Tiempo tiempo;

  const AnalisisVerbal(
      this.forma, this.infinitivo, this.persona, this.numero, this.tiempo);

  @override
  String toString() =>
      '$forma → $infinitivo, ${persona}ª ${numero == Numero.singular ? 'sg' : 'pl'}, ${tiempo.name}';
}

/// Fase 4: morfología del verbo con reglas propias.
///
/// Las reglas están en la BD:
///  * `terminaciones_es`: verbos regulares (raíz + terminación o
///    infinitivo + terminación para el futuro).
///  * `irregulares_es`: formas irregulares (vendrán, quieren, fue…).
/// El futuro con "ir a" lo arma el parser, que ve las tres palabras.
class MorfologiaVerbal {
  final Set<String> _infinitivos;
  final Set<String> _soloFuturoRegular;
  final List<Terminacion> _terminaciones;
  final List<FormaIrregular> _irregulares;

  MorfologiaVerbal({
    required Iterable<PalabraEs> verbos,
    required List<Terminacion> terminaciones,
    required List<FormaIrregular> irregulares,
  })  : _infinitivos = verbos.map((v) => v.forma).toSet(),
        _soloFuturoRegular = verbos
            .where((v) => v.rasgos.contains('solo_futuro_regular'))
            .map((v) => v.forma)
            .toSet(),
        _terminaciones = terminaciones,
        _irregulares = irregulares;

  bool esInfinitivo(String forma) => _infinitivos.contains(forma);

  /// Todas las lecturas posibles. Primero las irregulares.
  /// "envio" da dos: presente 1ª sg y pasado 3ª sg; el parser elige.
  List<AnalisisVerbal> analizar(String forma) => [
        for (final i in _irregulares)
          if (i.forma == forma)
            AnalisisVerbal(forma, i.infinitivo, i.persona, _numero(i.numero),
                Tiempo.values.byName(i.tiempo)),
        for (final inf in _infinitivos)
          for (final t in _terminaciones)
            if (_generar(inf, t) == forma)
              AnalisisVerbal(forma, inf, t.persona, _numero(t.numero),
                  Tiempo.values.byName(t.tiempo)),
      ];

  /// Todas las formas que el sistema sabe producir (vocabulario del corrector).
  Set<String> formasConocidas() => {
        ..._infinitivos,
        for (final i in _irregulares) i.forma,
        for (final inf in _infinitivos)
          for (final t in _terminaciones)
            if (_generar(inf, t) case final forma?) forma,
      };

  /// Aplica una terminación a un infinitivo, o null si no corresponde.
  String? _generar(String infinitivo, Terminacion t) {
    final clase = infinitivo.substring(infinitivo.length - 2); // ar / er / ir
    if (t.clase != '*' && t.clase != clase) return null;
    if (t.base == 'infinitivo') return infinitivo + t.terminacion; // futuro
    if (_soloFuturoRegular.contains(infinitivo)) return null; // ser, ir
    return infinitivo.substring(0, infinitivo.length - 2) + t.terminacion;
  }

  Numero _numero(String n) => n == 'sg' ? Numero.singular : Numero.plural;
}
