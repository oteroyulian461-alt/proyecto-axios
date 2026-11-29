import 'package:axios/src/datos/repositorio_espanol.dart';
import 'package:axios/src/espanol/diccionario_espanol.dart';
import 'package:axios/src/espanol/morfologia_verbal.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

void main() {
  final espanol = RepositorioEspanol(bdDePrueba().conexion);
  final morfo = MorfologiaVerbal(
    verbos: DiccionarioEspanol(espanol.palabras()).verbos(),
    terminaciones: espanol.terminaciones(),
    irregulares: espanol.irregulares(),
  );
  String primera(String forma) => morfo.analizar(forma).first.toString();

  test('regulares en los tres tiempos', () {
    expect(primera('llegan'), 'llegan → llegar, 3ª pl, presente');
    expect(primera('llegaron'), 'llegaron → llegar, 3ª pl, pasado');
    expect(primera('llegaran'), 'llegaran → llegar, 3ª pl, futuro');
    expect(primera('queremos'), 'queremos → querer, 1ª pl, presente');
    expect(primera('vimos'), 'vimos → ver, 1ª pl, pasado');
  });

  test('irregulares', () {
    expect(primera('vienen'), 'vienen → venir, 3ª pl, presente');
    expect(primera('vendran'), 'vendran → venir, 3ª pl, futuro');
    expect(primera('vamos'), 'vamos → ir, 1ª pl, presente');
    expect(primera('fue'), 'fue → ser, 3ª sg, pasado'); // bitácora #10
  });

  test('"envio" es ambiguo: presente 1ª sg y pasado 3ª sg', () {
    final lecturas = morfo.analizar('envio').map((a) => a.toString()).toList();
    expect(lecturas, [
      'envio → enviar, 1ª sg, presente',
      'envio → enviar, 3ª sg, pasado',
    ]);
  });

  test('una palabra que no es verbo no tiene lecturas', () {
    expect(morfo.analizar('naves'), isEmpty);
  });

  test('ser e ir no generan formas regulares falsas en presente', () {
    expect(morfo.analizar('so'), isEmpty); // "ser" → "s" + "o" no existe
  });

  test('formasConocidas incluye regulares, irregulares e infinitivos', () {
    final formas = morfo.formasConocidas();
    expect(formas, containsAll(['llegaron', 'vendran', 'esperar', 'envio']));
  });
}
