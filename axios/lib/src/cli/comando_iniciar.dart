import 'dart:io';

import '../aplicacion/contenedor.dart';
import 'comando.dart';

class ComandoIniciar implements Comando {
  @override
  String get nombre => 'iniciar';
  @override
  String get uso => 'iniciar';
  @override
  String get descripcion =>
      'Crea (o reinicia) la base de datos con el manual v0.7 y las señales de la semana 1.';

  @override
  int ejecutar(List<String> argumentos, Contenedor c) {
    c.bd.ejecutarScript('datos/esquema.sql');
    c.bd.ejecutarScript('datos/manual_v0_7.sql');
    final resumen =
        c.cargador().cargar('datos/senales_semana1.txt', DateTime.now());
    stdout.writeln('Base de datos lista. $resumen');
    return 0;
  }
}
