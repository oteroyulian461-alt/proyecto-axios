import 'dart:math';

/// Distancia de Levenshtein escrita a mano (programación dinámica con dos
/// filas). Cuenta inserciones, borrados y sustituciones.
///
///   distanciaLevenshtein('nabes', 'naves') == 1
///   distanciaLevenshtein('anos',  'años')  == 1
int distanciaLevenshtein(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;

  // Fila anterior: distancia de "" a cada prefijo de b → 0, 1, 2, …
  var anterior = List<int>.generate(b.length + 1, (j) => j);
  var actual = List<int>.filled(b.length + 1, 0);

  for (var i = 1; i <= a.length; i++) {
    actual[0] = i;
    for (var j = 1; j <= b.length; j++) {
      final costo = a[i - 1] == b[j - 1] ? 0 : 1;
      actual[j] = min(
        min(anterior[j] + 1, actual[j - 1] + 1), // borrar, insertar
        anterior[j - 1] + costo, // sustituir (o nada si son iguales)
      );
    }
    // La fila actual pasa a ser la anterior (se reutilizan las listas).
    final tmp = anterior;
    anterior = actual;
    actual = tmp;
  }
  return anterior[b.length];
}
