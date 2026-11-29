import 'package:axios/src/datos/repositorio_espanol.dart';
import 'package:axios/src/datos/repositorio_lexico.dart';
import 'package:axios/src/datos/repositorio_preguntas.dart';
import 'package:axios/src/datos/repositorio_reglas.dart';
import 'package:axios/src/datos/repositorio_senales.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

void main() {
  final bd = bdDePrueba();
  final lexico = RepositorioLexico(bd.conexion);
  final reglas = RepositorioReglas(bd.conexion);
  final espanol = RepositorioEspanol(bd.conexion);
  final senales = RepositorioSenales(bd.conexion);
  final preguntas = RepositorioPreguntas(bd.conexion);

  test('NAVE en Ozh es "gor" y en Kethari es "kum"', () {
    expect(lexico.formaDe('NAVE', 'ozh', fechaPrueba), 'gor');
    expect(lexico.formaDe('NAVE', 'kethari', fechaPrueba), 'kum');
  });

  test('La ʔ de Ozh se guarda y se lee bien', () {
    expect(lexico.formaDe('NOSOTROS_EXCL', 'ozh', fechaPrueba), 'ʔenka');
  });

  test('Las reglas salen de la BD (Kethari: base 6, SOV, pasado -ok)', () {
    expect(reglas.entero('kethari', 'base_numerica'), 6);
    expect(reglas.regla('kethari', 'orden'), 'SOV');
    expect(reglas.regla('kethari', 'sufijo_pasado'), 'ok');
    expect(reglas.lista('ozh', 'particulas'), ['zi', 'mar', 'tho']);
  });

  test('Cifras: Kethari llega hasta 5 (pai), Ozh hasta 9 (hev)', () {
    expect(reglas.cifras('kethari')[5], 'pai');
    expect(reglas.cifras('kethari')[6], isNull);
    expect(reglas.cifras('ozh')[9], 'hev');
  });

  test('Vocabulario español: "naves" apunta al concepto NAVE', () {
    final naves = espanol.palabras().firstWhere((p) => p.forma == 'naves');
    expect(naves.lema, 'NAVE');
    expect(naves.rasgos, contains('pl'));
  });

  test('Números en letras: "quince" = 15 y "mil" es multiplicador', () {
    expect(espanol.numeros()['quince']!.valor, 15);
    expect(espanol.numeros()['mil']!.tipo, 'multiplicador');
  });

  test('Versiones: una corrección NO borra la palabra anterior', () {
    lexico.registrar(
      concepto: 'HOGAR',
      lengua: 'kethari',
      forma: 'hoska',
      categoria: 'sustantivo',
      fuente: 'prueba de corrección',
      desde: DateTime(2026, 11, 20),
    );
    expect(lexico.formaDe('HOGAR', 'kethari', DateTime(2026, 11, 15)), 'hosk');
    expect(lexico.formaDe('HOGAR', 'kethari', DateTime(2026, 11, 25)), 'hoska');
    expect(lexico.historialDeConcepto('HOGAR')
        .where((e) => e.lengua == 'kethari').length, 2);
  });

  test('Señales: cargar la misma dos veces no la duplica', () {
    const s = Senal(3, 'Kethari', 'ra-sel kumesh vinok', 'Quince naves llegaron.');
    expect(senales.guardar(s, 'prueba.txt', fechaPrueba), isTrue);
    expect(senales.guardar(s, 'prueba.txt', fechaPrueba), isFalse);
    expect(senales.queContienen('kum').single, s);
  });

  test('Ninguna pregunta se pierde: se registra y se completa', () {
    final id = preguntas.registrar('Queremos paz', fechaPrueba);
    expect(preguntas.historial().single.estado, 'recibida');
    preguntas.completar(id, estado: 'aprobada', kethari: 'anir parn thal');
    expect(preguntas.historial().single.estado, 'aprobada');
    expect(preguntas.historial().single.kethari, 'anir parn thal');
  });
}
