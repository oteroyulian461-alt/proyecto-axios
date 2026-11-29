import 'package:axios/src/datos/repositorio_espanol.dart';
import 'package:axios/src/espanol/normalizador.dart';
import 'package:axios/src/espanol/numeros_en_letras.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

void main() {
  final espanol = RepositorioEspanol(bdDePrueba().conexion);
  final normalizador = Normalizador(ConversorNumerosEnLetras(espanol.numeros()));

  test('minúsculas, sin tildes, signos separados y números en cifras', () {
    final n = normalizador.normalizar('¿Cuándo LLEGAN dos mil quince naves?');
    expect(n.texto, '¿ cuando llegan 2015 naves ?');
    expect(n.esPregunta, isTrue);
  });

  test('sin signos de pregunta no es pregunta (bitácora #11)', () {
    final n = normalizador.normalizar('Queremos paz.');
    expect(n.texto, 'queremos paz');
    expect(n.esPregunta, isFalse);
  });

  test('la ñ se conserva: "AÑOS" → "años", no "anos"', () {
    expect(normalizador.normalizar('Cuántos AÑOS').texto, 'cuantos años');
  });

  test('guarda las mayúsculas a mitad de frase (bitácora #4)', () {
    final n = normalizador.normalizar('Van a la Tierra');
    expect(n.texto, 'van a la tierra');
    expect(n.enMayuscula, {'tierra'}); // "Van" es la primera: no cuenta
  });

  test('espacios repetidos y signos extra se limpian', () {
    expect(normalizador.normalizar('  ¡¿Vienen,   sus naves?!  ').texto,
        '¿ vienen sus naves ?');
  });
}
