import '../datos/repositorio_espanol.dart';
import '../datos/repositorio_reglas.dart';
import '../modelos/arbol.dart';
import '../modelos/errores.dart';
import '../modelos/resultados.dart';
import '../modelos/token.dart';
import 'diccionario_espanol.dart';
import 'morfologia_verbal.dart';
import 'normalizador.dart';

/// Resultado interno de `<grupo_verbal>`.
class _GrupoVerbal {
  final String concepto;
  final String infinitivo;
  final AnalisisVerbal analisis;
  final Tiempo tiempo;

  const _GrupoVerbal(this.concepto, this.infinitivo, this.analisis, this.tiempo);
}

/// Fase 5: analizador sintáctico DESCENDENTE RECURSIVO del español.
///
/// Cada método `_xxx` corresponde a una regla de la BNF que está en
/// `docs/gramatica_espanol.bnf`. Si la gramática cambia, cambian los dos.
///
/// Devuelve directamente la representación intermedia (fase 6).
class ParserEspanol {
  final DiccionarioEspanol _dic;
  final MorfologiaVerbal _morfo;
  final RepositorioReglas _reglas;

  late List<Token> _t;
  late int _i;
  late TextoNormalizado _norm;
  Traza? _traza;

  ParserEspanol(this._dic, this._morfo, this._reglas);

  Oracion analizar(List<Token> tokens, TextoNormalizado norm, {Traza? traza}) {
    _t = tokens;
    _i = 0;
    _norm = norm;
    _traza = traza;
    final oracion = _oracion();
    _traza?.anotar('5. Analizador sintáctico', 'La entrada cumple <oracion>.');
    return oracion;
  }

  // ───────────────────────── reglas de la BNF ─────────────────────────

  // <oracion> ::= ["¿"] [<interrogativo> [<sn>]] [<sn>] ["no"] [<clitico>]
  //               <grupo_verbal> [["a"] <sn>] ["?"] FIN
  Oracion _oracion() {
    if (_actual.tipo == TipoToken.abreInterrogacion) _i++;

    String? interrogativo;
    Entidad? snContado; // el sustantivo de "¿cuántas NAVES…?"
    if (_es('interrogativo')) {
      interrogativo = _dic.como(_actual.lexema, 'interrogativo')!.lema;
      _i++;
      if (interrogativo == _regla('interrogativo_cantidad')) snContado = _sn();
    }

    final snPrevio = _empiezaSn() ? _sn() : null;

    var negada = false;
    if (_es('negacion')) {
      negada = true;
      _i++;
    }

    Entidad? clitico;
    if (_es('clitico') && _esVerbo(1)) {
      clitico = _pronombre(_dic.como(_actual.lexema, 'clitico')!);
      _i++;
    }

    final preguntaPorSujeto = interrogativo == _regla('interrogativo_sujeto');
    final sujetoEsperado = snPrevio ??
        (preguntaPorSujeto ? const Entidad(concepto: '?', persona: 3) : null);
    final gv = _grupoVerbal(sujetoEsperado);

    Entidad? snPosterior;
    var conPreposicion = false;
    if (_es('preposicion') && _empiezaSn(1)) {
      _i++; // "a" personal: "visitar a ustedes"
      conPreposicion = true;
      snPosterior = _sn();
    } else if (_empiezaSn()) {
      snPosterior = _sn();
    }

    if (_actual.tipo == TipoToken.cierraInterrogacion) _i++;
    if (_actual.tipo != TipoToken.fin) _error('el final de la pregunta');

    return _armar(
      interrogativo: interrogativo,
      snContado: snContado,
      snPrevio: snPrevio,
      snPosterior: snPosterior,
      conPreposicion: conPreposicion,
      clitico: clitico,
      negada: negada,
      gv: gv,
    );
  }

  // <sn> ::= <pronombre> | [<articulo>] [<posesivo>] [<cantidad>] <sustantivo>
  Entidad _sn() {
    if (_es('pronombre') && !_siguienteEsNucleo()) {
      final p = _dic.como(_actual.lexema, 'pronombre')!;
      _i++;
      return _pronombre(p);
    }
    // Los artículos se consumen pero no se traducen: ninguna lengua los tiene.
    if (_es('articulo') && _siguienteEsNucleo()) _i++;

    Entidad? posesor;
    if (_es('posesivo')) {
      posesor = Entidad(
          concepto: _dic.como(_actual.lexema, 'posesivo')!.lema,
          esPronombre: true);
      _i++;
    }

    int? cantidad;
    if (_esNumero()) {
      cantidad = int.parse(_actual.lexema);
      final maximo = _reglas.entero('es', 'cantidad_maxima');
      if (cantidad > maximo) {
        throw ErrorTraduccion('sintáctico',
            'La cantidad $cantidad supera el máximo permitido ($maximo).');
      }
      _i++;
    }

    if (!_es('sustantivo')) _error('un sustantivo');
    final s = _dic.como(_actual.lexema, 'sustantivo')!;
    // "la Tierra" con mayúscula puede cambiar de concepto (bitácora #4).
    final concepto = (_norm.enMayuscula.contains(s.forma)
            ? _reglas.reglaOpcional('es', 'mayuscula:${s.forma}')
            : null) ??
        s.lema;
    _i++;

    final numero = cantidad != null
        ? (cantidad == 1 ? Numero.singular : Numero.plural)
        : (s.rasgos.contains('pl') ? Numero.plural : Numero.singular);
    return Entidad(
        concepto: concepto,
        numero: numero,
        cantidad: cantidad,
        posesor: posesor);
  }

  // <grupo_verbal> ::= <verbo_conjugado>
  //                  | <verbo_ir> <prep_perifrasis> <infinitivo>
  _GrupoVerbal _grupoVerbal(Entidad? sujetoEsperado) {
    if (!_esVerbo()) _error('un verbo');
    final opciones = _morfo.analizar(_actual.lexema);
    final analisis = _elegir(opciones, sujetoEsperado);
    _i++;
    _traza?.anotar(
      '4. Morfología verbal',
      opciones.length == 1
          ? '$analisis'
          : '$analisis   (otras lecturas: ${opciones.where((o) => o != analisis).join('; ')})',
    );

    final verboIr = _regla('verbo_perifrasis_futuro');
    final prep = _regla('preposicion_perifrasis');
    final esPerifrasis = analisis.infinitivo == verboIr &&
        analisis.tiempo == Tiempo.presente &&
        _mirar(0)?.lexema == prep &&
        _morfo.esInfinitivo(_mirar(1)?.lexema ?? '');
    if (esPerifrasis) {
      _i++; // "a"
      final infinitivo = _actual.lexema;
      _i++;
      _traza?.anotar('4. Morfología verbal',
          '"${analisis.forma} $prep $infinitivo" → futuro perifrástico de $infinitivo');
      return _GrupoVerbal(
          _conceptoVerbo(infinitivo), infinitivo, analisis, Tiempo.futuro);
    }
    return _GrupoVerbal(_conceptoVerbo(analisis.infinitivo),
        analisis.infinitivo, analisis, analisis.tiempo);
  }

  // ─────────────── construcción de la representación intermedia ───────────────

  Oracion _armar({
    required String? interrogativo,
    required Entidad? snContado,
    required Entidad? snPrevio,
    required Entidad? snPosterior,
    required bool conPreposicion,
    required Entidad? clitico,
    required bool negada,
    required _GrupoVerbal gv,
  }) {
    final intransitivo =
        _dic.como(gv.infinitivo, 'verbo')!.rasgos.contains('intransitivo');
    final preguntaPorSujeto = interrogativo == _regla('interrogativo_sujeto');

    Entidad? sujeto = snPrevio;
    Entidad? objeto = clitico;

    // "¿Cuántas naves vienen?" → sujeto; "¿Cuántas naves ven?" → objeto.
    if (snContado != null) {
      if (sujeto == null && intransitivo) {
        sujeto = snContado;
      } else {
        objeto ??= snContado;
      }
    }

    // "¿Cuándo llegan sus naves?": sujeto pospuesto de verbo intransitivo.
    if (snPosterior != null) {
      if (sujeto == null && intransitivo && !preguntaPorSujeto && !conPreposicion) {
        sujeto = snPosterior;
      } else if (objeto == null) {
        objeto = snPosterior;
      } else {
        throw ErrorTraduccion(
            'sintáctico', 'La oración tiene dos objetos; no está en la gramática.');
      }
    }

    // Sujeto omitido: se recupera con la persona del verbo (bitácora #6).
    var omitido = false;
    if (sujeto == null && !preguntaPorSujeto) {
      final a = gv.analisis;
      final clave =
          'sujeto_omitido_${a.persona}${a.numero == Numero.singular ? 'sg' : 'pl'}';
      sujeto = Entidad(
          concepto: _regla(clave),
          esPronombre: true,
          persona: a.persona,
          numero: a.numero);
      omitido = true;
    }

    final tipo = interrogativo != null
        ? TipoOracion.preguntaAbierta
        : _norm.esPregunta
            ? TipoOracion.preguntaSiNo
            : TipoOracion.afirmativa; // sin ¿? ni interrogativo (bitácora #11)

    return Oracion(
      tipo: tipo,
      predicado: gv.concepto,
      tiempo: gv.tiempo,
      negada: negada,
      interrogativo: interrogativo,
      sujeto: sujeto,
      objeto: objeto,
      sujetoOmitido: omitido,
    );
  }

  // ───────────────────────────── utilidades ─────────────────────────────

  Token get _actual => _t[_i];

  Token? _mirar(int k) => _i + k < _t.length ? _t[_i + k] : null;

  bool _es(String categoria, [int k = 0]) {
    final t = _mirar(k);
    return t != null &&
        t.tipo == TipoToken.palabra &&
        _dic.como(t.lexema, categoria) != null;
  }

  bool _esVerbo([int k = 0]) {
    final t = _mirar(k);
    return t != null &&
        t.tipo == TipoToken.palabra &&
        _morfo.analizar(t.lexema).isNotEmpty;
  }

  bool _esNumero([int k = 0]) => _mirar(k)?.tipo == TipoToken.numero;

  bool _empiezaSn([int k = 0]) {
    if (_es('clitico', k) && _esVerbo(k + 1)) return false; // "¿Los visitan?"
    return _es('articulo', k) ||
        _es('posesivo', k) ||
        _es('pronombre', k) ||
        _es('sustantivo', k) ||
        _esNumero(k);
  }

  /// "el mensaje" (artículo) frente a "él" (pronombre); "tu planeta" frente a "tú".
  bool _siguienteEsNucleo() =>
      _es('sustantivo', 1) || _es('posesivo', 1) || _esNumero(1);

  Entidad _pronombre(PalabraEs p) => Entidad(
        concepto: p.lema,
        esPronombre: true,
        persona: p.rasgos.contains('p1')
            ? 1
            : p.rasgos.contains('p2')
                ? 2
                : 3,
        numero: p.rasgos.contains('pl') ? Numero.plural : Numero.singular,
      );

  /// Si hay varias lecturas ("envio"), gana la que concuerda con el sujeto.
  AnalisisVerbal _elegir(List<AnalisisVerbal> opciones, Entidad? sujeto) {
    if (sujeto == null) return opciones.first;
    return opciones.firstWhere(
      (a) => a.persona == sujeto.persona && a.numero == sujeto.numero,
      orElse: () => opciones.first,
    );
  }

  String _conceptoVerbo(String infinitivo) =>
      _dic.como(infinitivo, 'verbo')?.lema ??
      (throw ErrorTraduccion(
          'morfológico', 'El verbo "$infinitivo" no está en el vocabulario.'));

  String _regla(String clave) => _reglas.regla('es', clave);

  Never _error(String esperado) {
    final llego = _actual.tipo == TipoToken.fin ? 'el final' : '"${_actual.lexema}"';
    throw ErrorTraduccion('sintáctico',
        'Se esperaba $esperado en la posición ${_actual.posicion}, pero llegó $llego.');
  }
}
