import 'dart:io';

import '../aplicacion/contenedor.dart';
import 'comando.dart';

class ComandoHistorial implements Comando {
  @override
  String get nombre => 'historial';
  @override
  String get uso => 'historial [desde AAAA-MM-DD]';
  @override
  String get descripcion => 'Lista lo que se tradujo y con qué resultado.';

  @override
  int ejecutar(List<String> argumentos, Contenedor c) {
    DateTime? desde;
    if (argumentos.length >= 2 && argumentos.first == 'desde') {
      desde = DateTime.tryParse(argumentos[1]);
      if (desde == null) {
        stderr.writeln('Fecha inválida "${argumentos[1]}". Uso: $uso');
        return 64;
      }
    }

    final registros = c.preguntas.historial(desde: desde);
    if (registros.isEmpty) {
      stdout.writeln('No hay preguntas registradas.');
      return 0;
    }
    for (final r in registros) {
      stdout.writeln('#${r.id}  ${r.fecha.substring(0, 19)}  [${r.estado}]  "${r.original}"');
      if (r.correcciones?.isNotEmpty ?? false) {
        stdout.writeln('     corregido: ${r.correcciones}');
      }
      if (r.kethari != null) stdout.writeln('     Kethari: ${r.kethari}');
      if (r.ozh != null) stdout.writeln('     Ozh:     ${r.ozh}');
      if (r.motivo != null) stdout.writeln('     motivo:  ${r.motivo}');
    }
    return 0;
  }
}
