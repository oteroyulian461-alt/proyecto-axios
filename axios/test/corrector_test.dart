import 'package:axios/src/espanol/corrector.dart';
import 'package:axios/src/modelos/token.dart';
import 'package:test/test.dart';

void main() {
  final corrector = Corrector({'naves', 'años', 'nos', 'paz', 'mensajes'},
      umbralCorto: 1, umbralLargo: 2, longitudLarga: 7);

  List<Token> tokens(String s) =>
      [for (final p in s.split(' ')) Token(TipoToken.palabra, p, 0)];

  test('regla 1: no altera palabras válidas', () {
    final r = corrector.corregir(tokens('naves paz'));
    expect(r.correcciones, isEmpty);
    expect(r.desconocidas, isEmpty);
  });

  test('corrige "nabes" → "naves" y lo registra', () {
    final r = corrector.corregir(tokens('nabes'));
    expect(r.tokens.single.lexema, 'naves');
    expect(r.correcciones.single.toString(), 'nabes → naves (distancia 1)');
  });

  test('regla 2: palabra larga admite distancia 2 ("mensages" → "mensajes")', () {
    final r = corrector.corregir(tokens('mensages'));
    expect(r.tokens.single.lexema, 'mensajes');
  });

  test('regla 3: empate "anos" → gana "años" (misma longitud), no "nos"', () {
    final r = corrector.corregir(tokens('anos'));
    expect(r.tokens.single.lexema, 'años');
  });

  test('regla 4: lo que está lejos no se adivina', () {
    final r = corrector.corregir(tokens('humanos'));
    expect(r.desconocidas.single.lexema, 'humanos');
    expect(r.correcciones, isEmpty);
  });

  test('los tokens desconocidos del AFD no se corrigen', () {
    final r = corrector.corregir([const Token(TipoToken.desconocido, 'nave5', 0)]);
    expect(r.desconocidas.single.lexema, 'nave5');
  });
}
