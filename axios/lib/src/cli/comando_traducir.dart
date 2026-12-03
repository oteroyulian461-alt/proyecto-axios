import 'dart:io';

import '../aplicacion/contenedor.dart';
import 'comando.dart';

class ComandoTraducir implements Comando {
  @override
  String get nombre => 'traducir';
  @override
  String get uso => 'traducir "<pregunta>" [--traza]';
  @override
  String get descripcion =>
      'Traduce a Kethari y Ozh y lo registra todo. --traza muestra cada fase.';

  @override
  int ejecutar(List<String> argumentos, Contenedor c) {
    final conTraza = argumentos.contains('--traza');
    final texto = argumentos.where((a) => a != '--traza').join(' ').trim();
    if (texto.isEmpty) {
      stderr.writeln('Uso: $uso');
      return 64;
    }

    final r = c.traductor().traducir(texto);

    if (conTraza) {
      for (final (fase, salida) in r.traza.pasos) {
        stdout.writeln('── $fase');
        stdout.writeln('   ${salida.replaceAll('\n', '\n   ')}');
      }
      stdout.writeln();
    }

    stdout.writeln('Pregunta #${r.idPregunta}: "$texto"');
    if (r.correcciones.isNotEmpty) {
      stdout.writeln('Correcciones: ${r.correcciones.join('; ')}');
    }
    if (r.aprobada) {
      stdout.writeln('Kethari: ${r.kethari}');
      stdout.writeln('Ozh:     ${r.ozh}');
      return 0;
    }
    stdout.writeln('NO SE TRANSMITE. ${r.motivo}');
    return 1;
  }
}
