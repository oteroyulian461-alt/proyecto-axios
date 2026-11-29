import 'package:axios/src/alien/conversor_numeros.dart';
import 'package:axios/src/datos/repositorio_espanol.dart';
import 'package:axios/src/datos/repositorio_reglas.dart';
import 'package:axios/src/espanol/numeros_en_letras.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

void main() {
  final bd = bdDePrueba();
  final conversor = ConversorNumerosAlien(RepositorioReglas(bd.conexion));
  final letras = ConversorNumerosEnLetras(RepositorioEspanol(bd.conexion).numeros());

  group('Kethari cuenta en base 6 (bitácora #1)', () {
    final casos = {
      0: 'vo',
      6: 'ti-vo', //  señal del día 7: "seis ciclos"
      15: 'ra-sel', // señal del día 3: "quince naves"
      2015: 'ti-sel-ti-pai-pai',
      9999: 'ti-ti-mok-ti-mok-sel', // el máximo permitido
    };
    casos.forEach((n, esperado) {
      test('$n → $esperado',
          () => expect(conversor.convertir(n, 'kethari', fechaPrueba), esperado));
    });
  });

  group('Ozh cuenta en base 10', () {
    final casos = {
      0: 'zu',
      6: 'sab', //     señal del día 7: "sab drüm"
      15: 'ois-ulo', // señal del día 3
      2015: 'dav-zu-ois-ulo',
    };
    casos.forEach((n, esperado) {
      test('$n → $esperado',
          () => expect(conversor.convertir(n, 'ozh', fechaPrueba), esperado));
    });
  });

  group('Números en letras → cifras', () {
    test('dos mil quince',
        () => expect(letras.convertir('dos mil quince naves'), '2015 naves'));
    test('treinta y dos',
        () => expect(letras.convertir('treinta y dos ciclos'), '32 ciclos'));
    test('nueve mil novecientos noventa y nueve',
        () => expect(letras.convertir('nueve mil novecientos noventa y nueve'), '9999'));
    test('mil solo vale 1000',
        () => expect(letras.convertir('mil naves'), '1000 naves'));
    test('"paz y luz" no se toca',
        () => expect(letras.convertir('paz y luz'), 'paz y luz'));
    test('"una nave" no se toca (un/una son artículo, bitácora #8)',
        () => expect(letras.convertir('una nave'), 'una nave'));
  });
}
