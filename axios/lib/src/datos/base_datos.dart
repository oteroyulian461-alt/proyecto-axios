import 'dart:io';

import 'package:sqlite3/sqlite3.dart';

/// Única responsabilidad: abrir y cerrar la conexión SQLite y ejecutar
/// scripts .sql. Las consultas viven en los repositorios.
class BaseDatos {
  final Database conexion;

  BaseDatos._(this.conexion);

  /// Abre (o crea) la base de datos en un archivo, p. ej. "axios.db".
  factory BaseDatos.abrir(String ruta) => BaseDatos._(sqlite3.open(ruta));

  /// Base temporal en memoria (para las pruebas automáticas).
  factory BaseDatos.enMemoria() => BaseDatos._(sqlite3.openInMemory());

  /// Ejecuta un archivo .sql completo (varias sentencias).
  void ejecutarScript(String ruta) =>
      conexion.execute(File(ruta).readAsStringSync());

  void cerrar() => conexion.close();
}
