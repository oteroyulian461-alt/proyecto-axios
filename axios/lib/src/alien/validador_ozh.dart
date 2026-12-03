import '../datos/repositorio_lexico.dart';
import '../datos/repositorio_reglas.dart';
import '../modelos/errores.dart';
import '../modelos/resultados.dart';
import 'lexer_alien.dart';

/// Fase 8b: vuelve a LEER una frase Ozh con su propia gramática.
///
///   <oracion> ::= [ʔoka | venu] [ne] <verbo> <particula> {<sn>} [<interrogativo>]
///   <verbo>   ::= [ʔa-] <raiz_verbal>
///   <particula> ::= zi | mar | tho          (obligatoria, regla 2)
///   <sn>      ::= <pronombre> | [<numero>] <sustantivo> [<pronombre>]
class ValidadorOzh {
  static const lengua = 'ozh';

  final RepositorioLexico _lexico;
  final RepositorioReglas _reglas;
  final LexerAlien _lexer;

  late Map<String, List<EntradaLexico>> _porForma;
  late Set<String> _cifras;
  late List<String> _particulas;
  late String _sep, _pasado, _futuro, _ne, _prefijoPregunta;
  late List<String> _t;
  late int _i;

  ValidadorOzh(this._lexico, this._reglas, this._lexer);

  ResultadoValidacion validar(String frase, DateTime fecha) {
    try {
      _cargar(fecha);
      _t = _lexer.analizar(frase, _r('alfabeto', fecha), lengua);
      _i = 0;
      _oracion();
      return ResultadoValidacion(true, '"$frase" cumple la gramática Ozh.');
    } on ErrorTraduccion catch (e) {
      return ResultadoValidacion(false, e.mensaje);
    }
  }

  void _oracion() {
    if (_t.isEmpty) _falla('la frase está vacía');
    if (_actualEs(_pasado) || _actualEs(_futuro)) _i++; // regla 3
    if (_actualEs(_ne)) _i++; // regla 4

    final esPregunta = _verbo();

    if (_i >= _t.length || !_particulas.contains(_t[_i])) {
      _falla('justo después del verbo debe ir una partícula '
          '(${_particulas.join(', ')}) — regla 2');
    }
    _i++;

    var sintagmas = 0;
    while (_i < _t.length && _empiezaSn()) {
      _sn();
      sintagmas++;
    }

    String? interrogativo;
    if (_i < _t.length && _tiene(_t[_i], 'interrogativo')) {
      interrogativo = _porForma[_t[_i]]!.first.concepto;
      _i++;
    }

    if (_i < _t.length) {
      _falla('sobra "${_t[_i]}" (orden VSO; el interrogativo va al final)');
    }
    if (interrogativo != null && !esPregunta) {
      _falla('hay palabra interrogativa pero el verbo no lleva "$_prefijoPregunta-" (regla 6)');
    }
    if (sintagmas == 0 && interrogativo != 'QUIEN') {
      _falla('falta el sujeto (regla 8)');
    }
    if (sintagmas > 2) _falla('hay más de dos sintagmas después del verbo');
  }

  /// Devuelve true si el verbo lleva el prefijo de pregunta.
  bool _verbo() {
    if (_i >= _t.length) _falla('falta el verbo');
    final v = _t[_i];
    if (_tiene(v, 'verbo')) {
      _i++;
      return false;
    }
    if (v.startsWith(_prefijoPregunta) &&
        _tiene(v.substring(_prefijoPregunta.length), 'verbo')) {
      _i++;
      return true;
    }
    _falla('"$v" no es un verbo Ozh válido');
  }

  void _sn() {
    if (_tiene(_t[_i], 'pronombre')) {
      _i++;
      return;
    }
    if (_esNumero(_t[_i])) _i++;
    if (_i >= _t.length || !_tiene(_t[_i], 'sustantivo')) {
      _falla('se esperaba un sustantivo Ozh en la posición $_i');
    }
    _i++;
    if (_i < _t.length && _tiene(_t[_i], 'pronombre')) _i++; // poseedor detrás (regla 7)
  }

  //  utilidades 

  void _cargar(DateTime fecha) {
    _porForma = {};
    for (final e in _lexico.vigentes(lengua, fecha)) {
      _porForma.putIfAbsent(e.forma, () => []).add(e);
    }
    _cifras = _reglas.cifras(lengua, en: fecha).values.toSet();
    _particulas = _reglas.lista(lengua, 'particulas', en: fecha);
    _sep = _r('separador_cifras', fecha);
    _pasado = _r('marcador_pasado', fecha);
    _futuro = _r('marcador_futuro', fecha);
    _ne = _r('palabra_negacion', fecha);
    _prefijoPregunta = _r('prefijo_pregunta', fecha);
  }

  String _r(String clave, DateTime fecha) =>
      _reglas.regla(lengua, clave, en: fecha);

  bool _actualEs(String forma) => _i < _t.length && _t[_i] == forma;

  bool _tiene(String forma, String categoria) =>
      _porForma[forma]?.any((e) => e.categoria == categoria) ?? false;

  bool _empiezaSn() =>
      _tiene(_t[_i], 'pronombre') ||
      _tiene(_t[_i], 'sustantivo') ||
      _esNumero(_t[_i]);

  bool _esNumero(String forma) => forma.split(_sep).every(_cifras.contains);

  Never _falla(String motivo) => throw ErrorTraduccion('validador Ozh', motivo);
}
