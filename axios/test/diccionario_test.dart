import 'package:axios/src/datos/repositorio_espanol.dart';
import 'package:axios/src/espanol/diccionario_espanol.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

void main() {
  final dic = DiccionarioEspanol(RepositorioEspanol(bdDePrueba().conexion).palabras());

  test('"el" es artículo y también pronombre', () {
    expect(dic.como('el', 'articulo'), isNotNull);
    expect(dic.como('el', 'pronombre')!.lema, 'EL');
  });

  test('"llegar" y "venir" apuntan al mismo concepto', () {
    expect(dic.como('llegar', 'verbo')!.lema, 'VENIR');
    expect(dic.como('venir', 'verbo')!.lema, 'VENIR');
  });

  test('"naves" no es verbo', () {
    expect(dic.como('naves', 'verbo'), isNull);
  });

  test('palabra desconocida → null, sin error', () {
    expect(dic.como('guerra', 'sustantivo'), isNull);
    expect(dic.entradas('guerra'), isEmpty);
  });
}
