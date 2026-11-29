import 'numeros_en_letras.dart';

/// Resultado de la fase 1.
class TextoNormalizado {
  final String original;
  final String texto;

  /// true si la entrada traía ¿ o ?.
  final bool esPregunta;

  /// Palabras que venían con mayúscula fuera del inicio ("la Tierra").
  /// Se guardan ANTES de pasar a minúsculas (bitácora #4).
  final Set<String> enMayuscula;

  const TextoNormalizado({
    required this.original,
    required this.texto,
    required this.esPregunta,
    required this.enMayuscula,
  });

  @override
  String toString() => texto;
}

/// Fase 1: normalizador.
///
/// Es la ÚNICA fase donde se permite usar RegExp (enunciado §5.1).
/// Minúsculas, sin tildes (la ñ se conserva), signos separados y números en
/// letras convertidos en cifras.
class Normalizador {
  final ConversorNumerosEnLetras _numeros;

  Normalizador(this._numeros);

  static const _sinTilde = {
    'á': 'a', 'é': 'e', 'í': 'i', 'ó': 'o', 'ú': 'u', 'ü': 'u', //
  };

  TextoNormalizado normalizar(String entrada) {
    final esPregunta = entrada.contains('?') || entrada.contains('¿');
    final enMayuscula = _palabrasConMayuscula(entrada);

    var t = _quitarTildes(entrada.toLowerCase());
    t = t.replaceAll('¿', ' ¿ ').replaceAll('?', ' ? ');
    t = t.replaceAll(RegExp(r'[¡!.,;:"]'), ' ');
    t = t.replaceAll(RegExp(r'\s+'), ' ').trim();
    t = _numeros.convertir(t);

    return TextoNormalizado(
      original: entrada,
      texto: t,
      esPregunta: esPregunta,
      enMayuscula: enMayuscula,
    );
  }

  String _quitarTildes(String s) =>
      s.split('').map((c) => _sinTilde[c] ?? c).join();

  Set<String> _palabrasConMayuscula(String entrada) {
    final palabras = entrada
        .replaceAll(RegExp(r'[¿?¡!.,;:"]'), ' ')
        .trim()
        .split(RegExp(r'\s+'));
    return {
      // La primera palabra se ignora: siempre puede ir en mayúscula.
      for (var i = 1; i < palabras.length; i++)
        if (palabras[i].isNotEmpty &&
            palabras[i][0] != palabras[i][0].toLowerCase())
          _quitarTildes(palabras[i].toLowerCase()),
    };
  }
}
