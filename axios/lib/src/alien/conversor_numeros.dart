import '../datos/repositorio_reglas.dart';
import '../modelos/errores.dart';

/// Escribe una cantidad en Kethari u Ozh.
///
/// La base y las cifras vienen de la BD:
///   Kethari → base 6  (bitácora #1): 15 = 2·6+3 → "ra-sel"
///   Ozh     → base 10:              15        → "ois-ulo"
class ConversorNumerosAlien {
  final RepositorioReglas _reglas;

  ConversorNumerosAlien(this._reglas);

  String convertir(int n, String lengua, DateTime en) {
    final base = _reglas.entero(lengua, 'base_numerica', en: en);
    final cifras = _reglas.cifras(lengua, en: en);
    final separador = _reglas.regla(lengua, 'separador_cifras', en: en);

    // Divisiones sucesivas: cada residuo es una cifra (de derecha a izquierda).
    final digitos = <int>[];
    var resto = n;
    do {
      digitos.insert(0, resto % base);
      resto ~/= base;
    } while (resto > 0);

    // Cada cifra se cambia por su palabra y se unen con "-".
    return digitos
        .map((d) =>
            cifras[d] ??
            (throw ErrorTraduccion(
                'números', 'La cifra $d no tiene palabra en $lengua.')))
        .join(separador);
  }
}
