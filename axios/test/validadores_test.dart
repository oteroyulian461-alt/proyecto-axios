import 'package:axios/src/alien/lexer_alien.dart';
import 'package:axios/src/alien/validador_kethari.dart';
import 'package:axios/src/alien/validador_ozh.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

void main() {
  final c = contenedorDePrueba();
  final kethari = ValidadorKethari(c.lexico, c.reglas, LexerAlien());
  final ozh = ValidadorOzh(c.lexico, c.reglas, LexerAlien());

  group('El validador Kethari acepta las señales reales', () {
    for (final s in [
      'anir ombraesh salok',
      'anul parn thal',
      'ra-sel kumesh vinok',
      'anir ulesh nukorok',
      'kom ulesh vinime ka',
      'sem ombra salok ka',
      'anul ti-vo lunesh tepime',
    ]) {
      test(s, () => expect(kethari.validar(s, fechaPrueba).valida, isTrue,
          reason: kethari.validar(s, fechaPrueba).detalle));
    }
  });

  group('El validador Ozh acepta las señales reales', () {
    for (final s in [
      'ʔoka dra zi ʔenka vesh',
      'lom tho oruvi ilu',
      'venu sur tho ois-ulo gor',
      'ne ʔim zi ʔenka gor',
      'ʔasur mar shavi wem',
      'ne tal mar shavi',
      'bo mar ʔen sab drüm',
    ]) {
      test(s, () => expect(ozh.validar(s, fechaPrueba).valida, isTrue,
          reason: ozh.validar(s, fechaPrueba).detalle));
    }
  });

  group('Y rechaza frases inválidas', () {
    final kethariMalas = {
      'anir parn': 'sin verbo',
      'sab kumesh vin': '"sab" (6) no existe en Kethari',
      'anir ra-sel kum sal': 'número > 1 sin plural -esh',
      'kom ulesh vinime': 'pregunta con "kom" sin "ka"',
      'anir thal parn': 'el verbo no va al final',
      'ʔen parn thal': 'carácter fuera del alfabeto',
    };
    kethariMalas.forEach((frase, porque) {
      test('Kethari "$frase" ($porque)',
          () => expect(kethari.validar(frase, fechaPrueba).valida, isFalse));
    });

    final ozhMalas = {
      'lom ʔenka ilu': 'sin partícula',
      'sur mar shavi wem': 'interrogativo sin ʔa-',
      'ʔasur mar wem shavi': 'interrogativo no está al final',
      'lom zi': 'sin sujeto',
      'lom zi ʔenka gorvi': 'palabra que no existe',
    };
    ozhMalas.forEach((frase, porque) {
      test('Ozh "$frase" ($porque)',
          () => expect(ozh.validar(frase, fechaPrueba).valida, isFalse));
    });
  });
}
