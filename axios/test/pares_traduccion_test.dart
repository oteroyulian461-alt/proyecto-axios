import 'package:axios/src/aplicacion/traductor.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

/// Pares (pregunta, Kethari esperado, Ozh esperado).
/// El enunciado pide AL MENOS 30 (§5.7): aquí van los primeros; completen
/// la lista con casos de cada fase (pasado, negación, posesivos, "ir a"…).
const pares = <(String, String, String)>[
  ('Queremos paz', 'anir parn thal', 'lom zi ʔenka ilu'),
  ('¿Cuándo llegarán sus naves?', 'kom ulesh kumesh vinime ka', 'venu ʔasur mar gor shavi wem'),
  ('cuantas naves vienen', 'kai kumesh vin ka', 'ʔasur mar gor wak'),
  ('¿Quién envió el mensaje?', 'sem ombra salok ka', 'ʔoka ʔadra mar vesh wis'),
  ('No vimos sus naves', 'anir ulesh kumesh nukorok', 'ʔoka ne ʔim zi ʔenka gor shavi'),
  ('¿Ustedes quieren paz?', 'ulesh parn thal ka', 'ʔalom mar shavi ilu'),
  ('Vamos a esperar seis ciclos', 'anir ti-vo lunesh tepime', 'venu bo zi ʔenka sab drüm'),
  ('Enviamos quince mensajes', 'anir ra-sel ombraesh sal', 'dra zi ʔenka ois-ulo vesh'),
  ('¿Vienen dos mil quince naves?', 'ti-sel-ti-pai-pai kumesh vin ka', 'ʔasur mar dav-zu-ois-ulo gor'),
  ('¿Qué quieren?', 'kel ulesh thal ka', 'ʔalom mar shavi wu'),
  ('¿Dónde está su hogar?', 'dor ulesh hosk mi ka', 'ʔaha mar beth shavi wor'),
  // Con errores de escritura: el corrector los arregla antes de traducir.
  ('cuando llegan las nabes', 'kom kumesh vin ka', 'ʔasur mar gor wem'),
];

void main() {
  late Traductor traductor;
  setUpAll(() => traductor = contenedorDePrueba().traductor());

  group('Pares pregunta → traducción', () {
    for (final (espanol, kethari, ozh) in pares) {
      test(espanol, () {
        final r = traductor.traducir(espanol, fecha: fechaPrueba);
        expect(r.aprobada, isTrue, reason: r.motivo);
        expect(r.kethari, kethari);
        expect(r.ozh, ozh);
      });
    }
  });

  group('Condiciones de Axios', () {
    test('palabra sin respaldo → se rechaza y se explica (no se inventa)', () {
      final r = traductor.traducir('¿Quieren armas?', fecha: fechaPrueba);
      expect(r.aprobada, isFalse);
      expect(r.motivo, contains('armas'));
      expect(r.kethari, isNull);
    });

    test('concepto sin traducción ("ir") → se rechaza', () {
      final r = traductor.traducir('¿Van a la Tierra?', fecha: fechaPrueba);
      expect(r.aprobada, isFalse);
      expect(r.motivo, contains('IR'));
    });

    test('ninguna pregunta se pierde: también las rechazadas quedan registradas', () {
      final c = contenedorDePrueba();
      final t = c.traductor();
      t.traducir('Queremos paz', fecha: fechaPrueba);
      t.traducir('¿Quieren armas?', fecha: fechaPrueba);
      final historial = c.preguntas.historial();
      expect(historial.map((h) => h.estado), ['aprobada', 'rechazada']);
    });
  });
}
