import '../datos/repositorio_lexico.dart';
import '../datos/repositorio_reglas.dart';
import '../modelos/arbol.dart';
import '../modelos/errores.dart';
import 'conversor_numeros.dart';

/// Fase 7b: genera Ozh a partir de la representación intermedia.
///
/// Aplica la gramática del manual §3.4:
///   [ʔoka|venu] [ne] [ʔa-]VERBO PARTÍCULA SUJETO OBJETO [interrogativo]
class GeneradorOzh {
  static const lengua = 'ozh';

  final RepositorioLexico _lexico;
  final RepositorioReglas _reglas;
  final ConversorNumerosAlien _numeros;
  late DateTime _fecha;

  GeneradorOzh(this._lexico, this._reglas, this._numeros);

  String generar(Oracion o, DateTime fecha) {
    _fecha = fecha;

    final verbo = (o.esPregunta ? _regla('prefijo_pregunta') : '') + // regla 6
        _palabra(o.predicado);
    // Regla 2: partícula obligatoria. Cuál usar es decisión de bitácora #3.
    final particula =
        _regla(o.esPregunta ? 'particula_pregunta' : 'particula_afirmacion');

    final bloques = <String, List<String>>{
      'V': [verbo, particula],
      'S': o.sujeto == null ? [] : _sn(o.sujeto!), // "wis" lo cubre (bitácora #12)
      'O': o.objeto == null ? [] : _sn(o.objeto!),
    };

    return [
      if (o.tiempo == Tiempo.pasado) _regla('marcador_pasado'), // regla 3: ʔoka
      if (o.tiempo == Tiempo.futuro) _regla('marcador_futuro'), // regla 3: venu
      if (o.negada) _regla('palabra_negacion'), // regla 4: ne
      for (final c in _regla('orden').split('')) ...bloques[c]!, // regla 1: VSO
      if (o.interrogativo != null) _palabra(o.interrogativo!), // regla 6: al final
    ].join(' ');
  }

  /// Regla 5: sin plural; la cantidad la da el número.
  List<String> _sn(Entidad e) {
    if (e.esPronombre) return [_palabra(e.concepto)];

    final nucleo = _palabra(e.concepto);
    final posesor = e.posesor == null ? <String>[] : [_palabra(e.posesor!.concepto)];
    final cantidad = e.cantidad == null
        ? <String>[]
        : [_numeros.convertir(e.cantidad!, lengua, _fecha)];
    final posesorAntes = _regla('posesor_posicion') == 'antes'; // regla 7: después
    final numeroAntes = _regla('numero_posicion') == 'antes';

    return [
      if (posesorAntes) ...posesor,
      if (numeroAntes) ...cantidad,
      nucleo,
      if (!numeroAntes) ...cantidad,
      if (!posesorAntes) ...posesor,
    ];
  }

  String _regla(String clave) => _reglas.regla(lengua, clave, en: _fecha);

  String _palabra(String concepto) =>
      _lexico.formaDe(concepto, lengua, _fecha) ??
      (throw ErrorTraduccion('generador Ozh',
          'El concepto $concepto no tiene respaldo en Ozh (ni en el manual ni en una señal). No se inventa.'));
}
