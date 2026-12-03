import '../modelos/errores.dart';

/// Analizador léxico de Kethari / Ozh (autómata de dos estados).
///
///   estado     | letra del alfabeto | espacio            | otro
///   -----------+--------------------+--------------------+--------
///   fuera      | dentro             | fuera              | ERROR
///   dentro     | dentro             | emite PALABRA      | ERROR
///
/// El alfabeto de cada lengua viene de la BD (regla 'alfabeto'): así un
/// "ʔ" dentro de una frase Kethari se rechaza de inmediato.
class LexerAlien {
  List<String> analizar(String frase, String alfabeto, String lengua) {
    final tokens = <String>[];
    final lexema = StringBuffer();
    var dentro = false;

    for (var i = 0; i < frase.length; i++) {
      final c = frase[i];
      if (c == ' ') {
        if (dentro) {
          tokens.add(lexema.toString());
          lexema.clear();
          dentro = false;
        }
        continue;
      }
      if (!alfabeto.contains(c)) {
        throw ErrorTraduccion('validador $lengua',
            'El carácter "$c" (posición $i) no pertenece al alfabeto de $lengua.');
      }
      lexema.write(c);
      dentro = true;
    }
    if (dentro) tokens.add(lexema.toString());
    return tokens;
  }
}
