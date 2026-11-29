import '../datos/repositorio_espanol.dart';

/// Convierte cantidades escritas en letras en cifras:
/// "dos mil quince naves" → "2015 naves".
///
/// Las palabras numéricas vienen de la tabla `numeros_es`:
///   tipo 'unidad'        → se suma (quince, doscientos, veintiún…)
///   tipo 'multiplicador' → multiplica lo acumulado (mil)
///   tipo 'conector'      → se ignora entre dos números ("treinta y dos")
class ConversorNumerosEnLetras {
  final Map<String, PalabraNumerica> _palabras;

  ConversorNumerosEnLetras(this._palabras);

  bool _esNumero(String p) {
    final n = _palabras[p];
    return n != null && n.tipo != 'conector';
  }

  bool _esConector(String p) => _palabras[p]?.tipo == 'conector';

  String convertir(String texto) {
    final palabras = texto.split(' ');
    final salida = <String>[];
    var i = 0;
    while (i < palabras.length) {
      // Palabra normal: se copia tal cual.
      if (!_esNumero(palabras[i])) {
        salida.add(palabras[i]);
        i++;
        continue;
      }
      // Empieza un número: se acumulan todas las palabras numéricas seguidas.
      var total = 0;
      var actual = 0;
      while (i < palabras.length) {
        final p = palabras[i];
        // "y" solo cuenta si está ENTRE dos números ("treinta y dos").
        if (_esConector(p) &&
            i + 1 < palabras.length &&
            _esNumero(palabras[i + 1])) {
          i++;
          continue;
        }
        if (!_esNumero(p)) break;
        final n = _palabras[p]!;
        if (n.tipo == 'multiplicador') {
          total += (actual == 0 ? 1 : actual) * n.valor; // "dos mil" = 2·1000
          actual = 0;
        } else {
          actual += n.valor;
        }
        i++;
      }
      salida.add('${total + actual}');
    }
    return salida.join(' ');
  }
}
