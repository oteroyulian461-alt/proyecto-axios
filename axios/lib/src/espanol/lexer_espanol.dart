import '../modelos/token.dart';

enum _Clase { letra, digito, abre, cierra, espacio, otro }

enum _Estado { inicio, palabra, numero, error }

/// Fase 2: analizador léxico del español.
///
/// Es un AUTÓMATA FINITO DETERMINISTA escrito a mano (sin RegExp).
///
/// Tabla de transiciones δ(estado, clase):
///
///   estado  | letra   | dígito  | ¿ ?            | espacio        | otro
///   --------+---------+---------+----------------+----------------+------
///   inicio  | palabra | numero  | emite signo    | inicio         | error
///   palabra | palabra | error   | emite PALABRA* | emite PALABRA  | error
///   numero  | error   | numero  | emite NUMERO*  | emite NUMERO   | error
///   error   | error   | error   | emite DESC.*   | emite DESC.    | error
///
///   (*) emite el token y vuelve a leer el mismo carácter desde `inicio`.
///
/// Cada token sale con la posición donde empieza.
class LexerEspanol {
  List<Token> analizar(String texto) {
    final tokens = <Token>[];
    final lexema = StringBuffer();
    var estado = _Estado.inicio;
    var inicio = 0;

    // Guarda el lexema acumulado como token y vuelve al estado inicial.
    void emitir() {
      final tipo = switch (estado) {
        _Estado.palabra => TipoToken.palabra,
        _Estado.numero => TipoToken.numero,
        _Estado.error => TipoToken.desconocido,
        _Estado.inicio => throw StateError('No hay lexema que emitir.'),
      };
      tokens.add(Token(tipo, lexema.toString(), inicio));
      lexema.clear();
      estado = _Estado.inicio;
    }

    var i = 0;
    while (i < texto.length) {
      final c = texto[i];
      final clase = _clasificar(c);

      switch (estado) {
        case _Estado.inicio:
          inicio = i;
          switch (clase) {
            case _Clase.letra:
              lexema.write(c);
              estado = _Estado.palabra;
            case _Clase.digito:
              lexema.write(c);
              estado = _Estado.numero;
            case _Clase.abre:
              tokens.add(Token(TipoToken.abreInterrogacion, c, i));
            case _Clase.cierra:
              tokens.add(Token(TipoToken.cierraInterrogacion, c, i));
            case _Clase.espacio:
              break;
            case _Clase.otro:
              lexema.write(c);
              estado = _Estado.error;
          }
          i++;

        case _Estado.palabra || _Estado.numero || _Estado.error:
          final esDelimitador = clase == _Clase.espacio ||
              clase == _Clase.abre ||
              clase == _Clase.cierra;
          if (esDelimitador) {
            emitir(); // no avanza: el delimitador se relee desde `inicio`
            continue;
          }
          final sigueIgual = switch (estado) {
            _Estado.palabra => clase == _Clase.letra,
            _Estado.numero => clase == _Clase.digito,
            _ => true,
          };
          lexema.write(c);
          if (!sigueIgual) estado = _Estado.error; // "nave5", "12ab"…
          i++;
      }
    }
    if (estado != _Estado.inicio) emitir();
    tokens.add(Token(TipoToken.fin, '', texto.length));
    return tokens;
  }

  /// Decide a qué clase pertenece un carácter (sin RegExp).
  _Clase _clasificar(String c) {
    if (c == '¿') return _Clase.abre;
    if (c == '?') return _Clase.cierra;
    if (c == ' ' || c == '\t' || c == '\n') return _Clase.espacio;
    final u = c.codeUnitAt(0);
    if (u >= 0x30 && u <= 0x39) return _Clase.digito; // 0-9
    if ((u >= 0x61 && u <= 0x7A) || c == 'ñ') return _Clase.letra; // a-z, ñ
    return _Clase.otro;
  }
}
