import 'dart:io';

import '../aplicacion/contenedor.dart';
import 'comando.dart';

class ComandoCargar implements Comando {
  @override
  String get nombre => 'cargar';
  @override
  String get uso => 'cargar <archivo>';
  @override
  String get descripcion =>
      'Incorpora un archivo de señales o una corrección del manual (sin recompilar).';

  @override
  int ejecutar(List<String> argumentos, Contenedor c) {
    if (argumentos.isEmpty) {
      stderr.writeln('Uso: $uso');
      return 64;
    }
    final ruta = argumentos.first;
    if (!File(ruta).existsSync()) {
      stderr.writeln('No existe el archivo "$ruta".');
      return 66;
    }
    final resumen = c.cargador().cargar(ruta, DateTime.now());
    stdout.writeln('Cargado "$ruta": $resumen');
    for (final e in resumen.errores) {
      stdout.writeln('  ⚠ $e');
    }
    return resumen.errores.isEmpty ? 0 : 1;
  }
}
