import '../modelos/resultados.dart';
import '../modelos/token.dart';
import 'levenshtein.dart';

/// Lo que entrega el corrector.
class ResultadoCorreccion {
  final List<Token> tokens;
  final List<Correccion> correcciones;

  /// Palabras que no se pudieron corregir con seguridad: no se traducen.
  final List<Token> desconocidas;

  const ResultadoCorreccion(this.tokens, this.correcciones, this.desconocidas);
}

/// Fase 3: corrector ortográfico con distancia de Levenshtein.
///
/// Reglas (bitácora #5):
///  * Una palabra que YA está en el vocabulario nunca se toca (rúbrica).
///  * Umbral: [umbralCorto] para palabras cortas, [umbralLargo] desde
///    [longitudLarga] letras.
///  * Empate: gana la candidata de la misma longitud ("anos" → "años", no
///    "nos"). Si sigue el empate, no se adivina.
class Corrector {
  final Set<String> _vocabulario;
  final int umbralCorto;
  final int umbralLargo;
  final int longitudLarga;

  Corrector(
    this._vocabulario, {
    required this.umbralCorto,
    required this.umbralLargo,
    required this.longitudLarga,
  });

  ResultadoCorreccion corregir(List<Token> tokens) {
    final salida = <Token>[];
    final correcciones = <Correccion>[];
    final desconocidas = <Token>[];

    for (final t in tokens) {
      if (t.tipo == TipoToken.desconocido) {
        // "nave5", "12ab": el AFD ya dijo que no es palabra válida.
        desconocidas.add(t);
        salida.add(t);
      } else if (t.tipo != TipoToken.palabra ||
          _vocabulario.contains(t.lexema)) {
        // Números, signos y palabras conocidas pasan sin tocarse.
        salida.add(t);
      } else {
        final candidata = _mejorCandidata(t.lexema);
        if (candidata == null) {
          desconocidas.add(t);
          salida.add(t);
        } else {
          correcciones.add(Correccion(t.lexema, candidata.$1, candidata.$2));
          salida.add(t.conLexema(candidata.$1)); // misma posición, palabra corregida
        }
      }
    }
    return ResultadoCorreccion(salida, correcciones, desconocidas);
  }

  /// Devuelve (palabra, distancia) o null si no hay una candidata segura.
  (String, int)? _mejorCandidata(String palabra) {
    final umbral =
        palabra.length >= longitudLarga ? umbralLargo : umbralCorto;
    var mejor = umbral + 1;
    var candidatas = <String>[];

    for (final v in _vocabulario) {
      // Atajo: si las longitudes difieren más que el umbral, imposible.
      if ((v.length - palabra.length).abs() > umbral) continue;
      final d = distanciaLevenshtein(palabra, v);
      if (d > umbral) continue; // fuera del umbral: no es candidata
      if (d < mejor) {
        mejor = d;
        candidatas = [v];
      } else if (d == mejor) {
        candidatas.add(v);
      }
    }

    if (candidatas.isEmpty) return null;
    if (candidatas.length == 1) return (candidatas.first, mejor);

    // Empate: desempata la misma longitud; si sigue el empate, no se adivina.
    final mismaLongitud =
        candidatas.where((c) => c.length == palabra.length).toList();
    return mismaLongitud.length == 1 ? (mismaLongitud.first, mejor) : null;
  }
}
