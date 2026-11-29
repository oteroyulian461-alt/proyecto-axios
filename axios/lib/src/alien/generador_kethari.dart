import '../datos/repositorio_lexico.dart';
import '../datos/repositorio_reglas.dart';
import '../modelos/arbol.dart';
import '../modelos/errores.dart';
import 'conversor_numeros.dart';

/// Fase 7a: genera Kethari a partir de la representación intermedia.
///
/// Aplica la gramática del manual §3.3. Las palabras, afijos, partículas y
/// el orden se leen de la BD; aquí solo está el ALGORITMO.
class GeneradorKethari {
  static const lengua = 'kethari';

  final RepositorioLexico _lexico;
  final RepositorioReglas _reglas;
  final ConversorNumerosAlien _numeros;
  late DateTime _fecha;

  GeneradorKethari(this._lexico, this._reglas, this._numeros);

  String generar(Oracion o, DateTime fecha) {
    _fecha = fecha;
    final bloques = <String, List<String>>{
      'S': o.sujeto == null ? [] : _sn(o.sujeto!), // regla 2 (o "sem" lo cubre)
      'O': o.objeto == null ? [] : _sn(o.objeto!),
      'V': [_verbo(o)],
    };
    return [
      if (o.interrogativo != null) _palabra(o.interrogativo!), // regla 7: al principio
      for (final c in _regla('orden').split('')) ...bloques[c]!, // regla 1: SOV
      if (o.esPregunta) _regla('particula_pregunta'), // regla 7: "ka"
    ].join(' ');
  }

  List<String> _sn(Entidad e) {
    if (e.esPronombre) return [_palabra(e.concepto)];

    var nucleo = _palabra(e.concepto);
    if (e.numero == Numero.plural) nucleo += _regla('sufijo_plural'); // regla 5

    final posesor = e.posesor == null ? <String>[] : [_palabra(e.posesor!.concepto)];
    final cantidad = e.cantidad == null
        ? <String>[]
        : [_numeros.convertir(e.cantidad!, lengua, _fecha)];
    final posesorAntes = _regla('posesor_posicion') == 'antes'; // regla 8
    final numeroAntes = _regla('numero_posicion') == 'antes'; // regla 6

    return [
      if (posesorAntes) ...posesor,
      if (numeroAntes) ...cantidad,
      nucleo,
      if (!numeroAntes) ...cantidad,
      if (!posesorAntes) ...posesor,
    ];
  }

  String _verbo(Oracion o) {
    var v = _palabra(o.predicado);
    if (o.negada) v = _regla('prefijo_negacion') + v; // regla 4: nu-
    return switch (o.tiempo) {
      // regla 3
      Tiempo.pasado => v + _regla('sufijo_pasado'),
      Tiempo.futuro => v + _regla('sufijo_futuro'),
      Tiempo.presente => v,
    };
  }

  String _regla(String clave) => _reglas.regla(lengua, clave, en: _fecha);

  /// Condición 3 de Axios: "No se inventa nada".
  String _palabra(String concepto) =>
      _lexico.formaDe(concepto, lengua, _fecha) ??
      (throw ErrorTraduccion('generador Kethari',
          'El concepto $concepto no tiene respaldo en Kethari (ni en el manual ni en una señal). No se inventa.'));
}
