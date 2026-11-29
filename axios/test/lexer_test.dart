import 'package:axios/src/espanol/lexer_espanol.dart';
import 'package:axios/src/modelos/token.dart';
import 'package:test/test.dart';

void main() {
  final lexer = LexerEspanol();
  String ver(String texto) => lexer.analizar(texto).join('  ');

  test('pregunta completa: tipos y posiciones', () {
    expect(
      ver('¿ cuando llegan 2015 naves ?'),
      'abreInterrogacion("¿")@0  palabra("cuando")@2  palabra("llegan")@9  '
      'numero("2015")@16  palabra("naves")@21  cierraInterrogacion("?")@27  fin("")@28',
    );
  });

  test('signo pegado a la palabra: "naves?" da dos tokens', () {
    expect(ver('naves?'),
        'palabra("naves")@0  cierraInterrogacion("?")@5  fin("")@6');
  });

  test('la ñ es letra', () {
    expect(lexer.analizar('años').first.tipo, TipoToken.palabra);
  });

  test('letras y dígitos mezclados → desconocido', () {
    expect(ver('nave5 ok'),
        'desconocido("nave5")@0  palabra("ok")@6  fin("")@8');
    expect(lexer.analizar('12ab').first.tipo, TipoToken.desconocido);
  });

  test('texto vacío solo tiene el token fin', () {
    expect(ver(''), 'fin("")@0');
  });
}
