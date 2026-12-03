import 'dart:io';

import '../aplicacion/contenedor.dart';
import 'comando.dart';

class ComandoPalabra implements Comando {
  @override
  String get nombre => 'palabra';
  @override
  String get uso => 'palabra <término> [en AAAA-MM-DD]';
  @override
  String get descripcion =>
      'Muestra lo que el sistema sabe de una palabra en las tres lenguas '
      '(y qué significaba en una fecha).';

  @override
  int ejecutar(List<String> argumentos, Contenedor c) {
    if (argumentos.isEmpty) {
      stderr.writeln('Uso: $uso');
      return 64;
    }
    final termino = argumentos.first.toLowerCase();
    final enFecha = argumentos.length >= 3 && argumentos[1] == 'en'
        ? DateTime.tryParse(argumentos[2])
        : null;

    // 1. Español → concepto
    final enEspanol =
        c.espanol.palabras().where((p) => p.forma == termino).toList();
    for (final p in enEspanol) {
      stdout.writeln('Español  "${p.forma}": ${p.categoria} → concepto ${p.lema}');
    }

    // 2. Conceptos relacionados (por español o por forma alienígena)
    final conceptos = {
      ...enEspanol.map((p) => p.lema).where((l) => l.isNotEmpty),
      ...c.lexico.conceptosConForma(termino),
    };
    if (conceptos.isEmpty) {
      stdout.writeln('No hay nada registrado sobre "$termino".');
      return 1;
    }

    for (final concepto in conceptos) {
      stdout.writeln('\nConcepto $concepto');
      for (final e in c.lexico.historialDeConcepto(concepto)) {
        final hasta = e.vigenteHasta?.substring(0, 10) ?? 'hoy';
        stdout.writeln('  ${e.lengua.padRight(8)} ${e.forma.padRight(10)} '
            '${e.categoria.padRight(14)} ${e.vigenteDesde.substring(0, 10)} → $hasta   (${e.fuente})');
      }
      if (enFecha != null) {
        final k = c.lexico.formaDe(concepto, 'kethari', enFecha) ?? '—';
        final o = c.lexico.formaDe(concepto, 'ozh', enFecha) ?? '—';
        stdout.writeln('  El ${argumentos[2]} se creía: Kethari "$k", Ozh "$o"');
      }
    }

    // 3. Señales donde aparece
    final formas = {
      termino,
      for (final concepto in conceptos)
        for (final e in c.lexico.historialDeConcepto(concepto)) e.forma,
    };
    final senales = {for (final f in formas) ...c.senales.queContienen(f)};
    if (senales.isNotEmpty) {
      stdout.writeln('\nAparece en señales:');
      for (final s in senales) {
        stdout.writeln('  $s');
      }
    }
    return 0;
  }
}
