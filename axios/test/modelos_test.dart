// test/modelos_test.dart
// Prueba del Paso 1: comprueba que los modelos (Token y árbol
// intermedio) se construyen y se describen correctamente.


// Importa el árbol intermedio (Oracion, Entidad, Tiempo, Numero…).
import 'package:axios/src/modelos/arbol.dart';
// Importa Token y TipoToken.
import 'package:axios/src/modelos/token.dart';
// Librería oficial de pruebas de Dart: da test() y expect().
import 'package:test/test.dart';

// main() agrupa todas las pruebas del archivo. `dart test` lo ejecuta.
void main() {

  // ── PRUEBA 1 ─  // Verifica que un Token se muestra como texto con su tipo, su
  // lexema y su posición. Esto importa porque el modo --traza y
  // los mensajes de error van a imprimir los tokens así.
  test('Token muestra tipo, lexema y posición', () {
    // Se crea a mano el token que el AFD produciría para la palabra
    // "naves" cuando empieza en la posición 18 del texto.
    const token = Token(TipoToken.palabra, 'naves', 18);

    // expect(lo_que_obtuve, lo_que_esperaba)
    // Si no coinciden, la prueba falla y Dart dice qué salió distinto.
    expect(token.toString(), 'palabra("naves")@18');
  });

  // ── PRUEBA 2 
  // Arma A MANO el árbol de "¿Cuándo llegarán sus naves?".
  // Es el mismo árbol que más adelante producirá el parser (Paso 4),
  // así que esta prueba deja escrito desde ya el "contrato":
  // el parser tendrá que entregar exactamente esta estructura.
  test('Árbol de "¿Cuándo llegarán sus naves?"', () {
    const oracion = Oracion(
      tipo: TipoOracion.preguntaAbierta, // tiene palabra interrogativa
      interrogativo: 'CUANDO',           // concepto, no la palabra "cuándo"
      predicado: 'VENIR',                // "llegar" y "venir" → mismo concepto
      tiempo: Tiempo.futuro,             // "llegarán"
      sujeto: Entidad(                   // "sus naves"
        concepto: 'NAVE',
        numero: Numero.plural,
        posesor: Entidad(                // "sus" = de ustedes (bitácora #7)
          concepto: 'USTEDES',
          esPronombre: true,
        ),
      ),
    );

    // Comprueba que el getter esPregunta reconoce que es pregunta.
    expect(oracion.esPregunta, isTrue);

    // Comprueba que describir() resume bien el sujeto.
    expect(oracion.sujeto!.describir(), 'NAVE, plural, de USTEDES');

    // No es una comprobación: solo imprime el árbol en la consola
    // para que lo veas. Así se verá también en el modo --traza.
    print(oracion.describir());
  });
}