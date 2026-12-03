import '../datos/repositorio_lexico.dart';
import '../datos/repositorio_reglas.dart';
import '../modelos/errores.dart';
import '../modelos/resultados.dart';
import 'lexer_alien.dart';

/// Fase 8a: vuelve a LEER una frase Kethari con su propia gramática.
///
/// Es independiente del generador: no reutiliza su código, solo el léxico y
/// las reglas de la BD. Si la frase no cumple, no se transmite (condición 2).
///
///   <oracion> ::= [<interrogativo>] {<sn>} <verbo> [ka]
///   <sn>      ::= <pronombre> | [<pronombre>] [<numero>] <sustantivo>[-esh]
///   <verbo>   ::= [nu-] <raiz_verbal> [-ok | -ime]
///   <numero>  ::= <cifra> {"-" <cifra>}
class ValidadorKethari {
  static const lengua = 'kethari';

  final RepositorioLexico _lexico;
  final RepositorioReglas _reglas;
  final LexerAlien _lexer;

  late Map<String, List<EntradaLexico>> _porForma;
  late Set<String> _cifras;
  late String _sep, _plural, _neg, _pasado, _futuro, _ka;
  late List<String> _t;
  late int _i;

  ValidadorKethari(this._lexico, this._reglas, this._lexer);

  ResultadoValidacion validar(String frase, DateTime fecha) {
    try {
      _cargar(fecha);
      _t = _lexer.analizar(frase, _r('alfabeto', fecha), lengua);
      _i = 0;
      _oracion();
      return ResultadoValidacion(true, '"$frase" cumple la gramática Kethari.');
    } on ErrorTraduccion catch (e) {
      return ResultadoValidacion(false, e.mensaje);
    }
  }

  void _oracion() {
    if (_t.isEmpty) _falla('la frase está vacía');

    String? interrogativo;
    if (_tiene(_t[_i], 'interrogativo')) {
      interrogativo = _concepto(_t[_i]);
      _i++;
    }

    var sintagmas = 0;
    while (_i < _t.length && _empiezaSn()) {
      _sn();
      sintagmas++;
    }
    if (sintagmas > 2) _falla('hay más de dos sintagmas antes del verbo');
    if (sintagmas == 0 && interrogativo != 'QUIEN') {
      _falla('falta el sujeto (regla 2)');
    }

    _verbo();

    final terminaEnKa = _i < _t.length && _t[_i] == _ka;
    if (terminaEnKa) _i++;
    if (interrogativo != null && !terminaEnKa) {
      _falla('una pregunta con palabra interrogativa debe terminar en "$_ka" (regla 7)');
    }
    if (_i < _t.length) {
      _falla('sobra "${_t[_i]}": el verbo va al final (orden SOV, regla 1)');
    }
  }

  void _sn() {
    if (_tiene(_t[_i], 'pronombre')) {
      _i++;
      final siguePoseido =
          _i < _t.length && (_esNumero(_t[_i]) || _sustantivo(_t[_i]) != null);
      if (!siguePoseido) return; // pronombre solo
    }

    int? cantidad;
    if (_i < _t.length && _esNumero(_t[_i])) {
      cantidad = _leerNumero(_t[_i]);
      _i++;
    }
    if (_i >= _t.length) _falla('se esperaba un sustantivo');

    final esPlural = _sustantivo(_t[_i]) ??
        _falla('"${_t[_i]}" no es un sustantivo Kethari conocido');
    if (cantidad != null && cantidad > 1 && !esPlural) {
      _falla('"${_t[_i]}" va con $cantidad y debe llevar -$_plural (regla 5)');
    }
    _i++;
  }

  void _verbo() {
    if (_i >= _t.length) _falla('falta el verbo al final (orden SOV)');
    final v = _t[_i];
    for (final pre in ['', _neg]) {
      for (final suf in ['', _pasado, _futuro]) {
        if (v.length <= pre.length + suf.length) continue;
        if (!v.startsWith(pre) || !v.endsWith(suf)) continue;
        final raiz = v.substring(pre.length, v.length - suf.length);
        if (_tiene(raiz, 'verbo')) {
          _i++;
          return;
        }
      }
    }
    _falla('"$v" no es un verbo Kethari válido');
  }

  //  utilidades 

  void _cargar(DateTime fecha) {
    _porForma = {};
    for (final e in _lexico.vigentes(lengua, fecha)) {
      _porForma.putIfAbsent(e.forma, () => []).add(e);
    }
    _cifras = _reglas.cifras(lengua, en: fecha).values.toSet();
    _sep = _r('separador_cifras', fecha);
    _plural = _r('sufijo_plural', fecha);
    _neg = _r('prefijo_negacion', fecha);
    _pasado = _r('sufijo_pasado', fecha);
    _futuro = _r('sufijo_futuro', fecha);
    _ka = _r('particula_pregunta', fecha);
  }

  String _r(String clave, DateTime fecha) =>
      _reglas.regla(lengua, clave, en: fecha);

  bool _tiene(String forma, String categoria) =>
      _porForma[forma]?.any((e) => e.categoria == categoria) ?? false;

  String _concepto(String forma) => _porForma[forma]!.first.concepto;

  bool _empiezaSn() =>
      _tiene(_t[_i], 'pronombre') ||
      _esNumero(_t[_i]) ||
      _sustantivo(_t[_i]) != null;

  /// null si no es sustantivo; si lo es, indica si viene en plural.
  bool? _sustantivo(String forma) {
    if (_tiene(forma, 'sustantivo')) return false;
    if (forma.endsWith(_plural) &&
        _tiene(forma.substring(0, forma.length - _plural.length), 'sustantivo')) {
      return true;
    }
    return null;
  }

  bool _esNumero(String forma) => forma.split(_sep).every(_cifras.contains);

  int _leerNumero(String forma) {
    final valorDe = {
      for (final e in _reglas.cifras(lengua).entries) e.value: e.key
    };
    final base = _reglas.entero(lengua, 'base_numerica');
    return forma.split(_sep).fold(0, (acc, c) => acc * base + valorDe[c]!);
  }

  Never _falla(String motivo) => throw ErrorTraduccion('validador Kethari', motivo);
}
