import 'dart:convert';
import 'dart:io';

import 'package:axios/src/aplicacion/contenedor.dart';
import 'package:axios/src/cli/comando.dart';
import 'package:axios/src/cli/comando_cargar.dart';
import 'package:axios/src/cli/comando_historial.dart';
import 'package:axios/src/cli/comando_iniciar.dart';
import 'package:axios/src/cli/comando_palabra.dart';
import 'package:axios/src/cli/comando_traducir.dart';
import 'package:axios/src/datos/base_datos.dart';

/// Punto de entrada. Solo elige la orden y la ejecuta.
///
///   dart run bin/axios.dart iniciar
///   dart run bin/axios.dart traducir "¿Cuándo llegan sus naves?" --traza
void main(List<String> argumentos) {
  stdout.encoding = utf8; // para ver ʔ y ü en PowerShell (además: chcp 65001)

  final comandos = <Comando>[
    ComandoIniciar(),
    ComandoTraducir(),
    ComandoCargar(),
    ComandoHistorial(),
    ComandoPalabra(),
  ];

  final comando = argumentos.isEmpty
      ? null
      : comandos.where((c) => c.nombre == argumentos.first).firstOrNull;
  if (comando == null) {
    stdout.writeln('Traductor Axios — español → Kethari / Ozh\n');
    for (final c in comandos) {
      stdout.writeln('  ${c.uso.padRight(36)} ${c.descripcion}');
    }
    exitCode = argumentos.isEmpty ? 0 : 64;
    return;
  }

  final ruta = Platform.environment['AXIOS_DB'] ?? 'axios.db';
  final bd = BaseDatos.abrir(ruta);
  try {
    exitCode = comando.ejecutar(argumentos.sublist(1), Contenedor(bd));
  } finally {
    bd.cerrar();
  }
}
