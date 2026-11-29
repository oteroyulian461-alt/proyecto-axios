import 'package:axios/src/espanol/levenshtein.dart';
import 'package:test/test.dart';

void main() {
  group('distanciaLevenshtein', () {
    test('casos clásicos', () {
      expect(distanciaLevenshtein('kitten', 'sitting'), 3);
      expect(distanciaLevenshtein('', 'abc'), 3);
      expect(distanciaLevenshtein('nave', 'nave'), 0);
    });
    test('errores típicos de los funcionarios', () {
      expect(distanciaLevenshtein('nabes', 'naves'), 1); // sustituir
      expect(distanciaLevenshtein('nave', 'naves'), 1); // insertar
      expect(distanciaLevenshtein('navess', 'naves'), 1); // borrar
      expect(distanciaLevenshtein('anos', 'años'), 1); // sin ñ
    });
    test('el riesgo de la bitácora #5: "guerra" está a 1 de "querra"', () {
      expect(distanciaLevenshtein('guerra', 'querra'), 1);
    });
  });
}
