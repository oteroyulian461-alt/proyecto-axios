import 'package:axios/src/datos/repositorio_espanol.dart';
import 'package:axios/src/datos/repositorio_reglas.dart';
import 'package:axios/src/espanol/diccionario_espanol.dart';
import 'package:axios/src/espanol/lexer_espanol.dart';
import 'package:axios/src/espanol/morfologia_verbal.dart';
import 'package:axios/src/espanol/normalizador.dart';
import 'package:axios/src/espanol/numeros_en_letras.dart';
import 'package:axios/src/espanol/parser_espanol.dart';
import 'package:axios/src/modelos/arbol.dart';
import 'package:axios/src/modelos/errores.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

void main() {
  final bd = bdDePrueba();
  final espanol = RepositorioEspanol(bd.conexion);
  final dic = DiccionarioEspanol(espanol.palabras());
  final morfo = MorfologiaVerbal(
    verbos: dic.verbos(),
    terminaciones: espanol.terminaciones(),
    irregulares: espanol.irregulares(),
  );
  final normalizador = Normalizador(ConversorNumerosEnLetras(espanol.numeros()));
  final lexer = LexerEspanol();
  final parser = ParserEspanol(dic, morfo, RepositorioReglas(bd.conexion));

  // Ayudante: frase en español → árbol.
  Oracion analizar(String frase) {
    final norm = normalizador.normalizar(frase);
    return parser.analizar(lexer.analizar(norm.texto), norm);
  }

  test('"¿Cuándo llegarán sus naves?" (el mismo árbol del Paso 1)', () {
    expect(analizar('¿Cuándo llegarán sus naves?').describir(),
        'Oracion(preguntaAbierta)\n'
        '  predicado: VENIR, tiempo: futuro, negada: false\n'
        '  interrogativo: CUANDO\n'
        '  sujeto: NAVE, plural, de USTEDES');
  });

  test('"Queremos paz": sujeto omitido → NOSOTROS_EXCL (bitácora #2 y #6)', () {
    final o = analizar('Queremos paz');
    expect(o.tipo, TipoOracion.afirmativa);
    expect(o.predicado, 'QUERER');
    expect(o.sujeto!.concepto, 'NOSOTROS_EXCL');
    expect(o.sujetoOmitido, isTrue);
    expect(o.objeto!.concepto, 'PAZ');
  });

  test('"¿Quién envió el mensaje?": el sujeto es "quién" y "envio" es pasado', () {
    final o = analizar('¿Quién envió el mensaje?');
    expect(o.interrogativo, 'QUIEN');
    expect(o.sujeto, isNull);
    expect(o.tiempo, Tiempo.pasado);
    expect(o.objeto!.concepto, 'MENSAJE'); // "el" fue artículo
  });

  test('"Vamos a esperar seis ciclos": futuro perifrástico y cantidad', () {
    final o = analizar('Vamos a esperar seis ciclos');
    expect(o.predicado, 'ESPERAR');
    expect(o.tiempo, Tiempo.futuro);
    expect(o.objeto!.describir(), 'CICLO, plural, cantidad=6');
  });

  test('"No vimos sus naves": negación y pasado', () {
    final o = analizar('No vimos sus naves');
    expect(o.negada, isTrue);
    expect(o.tiempo, Tiempo.pasado);
    expect(o.objeto!.describir(), 'NAVE, plural, de USTEDES');
  });

  test('"cuantas naves vienen": sin signos pero con interrogativo', () {
    final o = analizar('cuantas naves vienen');
    expect(o.tipo, TipoOracion.preguntaAbierta);
    expect(o.interrogativo, 'CUANTOS');
    expect(o.sujeto!.concepto, 'NAVE');
  });

  test('"¿Van a la Tierra?": con "a" no es sujeto, y Tierra → PLANETA', () {
    final o = analizar('¿Van a la Tierra?');
    expect(o.predicado, 'IR');
    expect(o.sujeto!.concepto, 'USTEDES');
    expect(o.objeto!.concepto, 'PLANETA');
  });

  test('sin verbo → error sintáctico con posición', () {
    expect(
      () => analizar('naves paz'),
      throwsA(isA<ErrorTraduccion>()
          .having((e) => e.mensaje, 'mensaje', contains('Se esperaba un verbo'))),
    );
  });
}
