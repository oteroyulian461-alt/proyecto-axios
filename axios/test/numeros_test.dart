import 'package:axios/src/alien/conversor_numeros.dart';
import 'package:axios/src/datos/repositorio_reglas.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

void main() {
  final reglas = RepositorioReglas(bdDePrueba().conexion);
  final conversor = ConversorNumerosAlien(reglas);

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
}
