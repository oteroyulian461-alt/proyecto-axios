import 'dart:convert';
import 'dart:io';

import '../datos/repositorio_lexico.dart';
import '../datos/repositorio_reglas.dart';
import '../datos/repositorio_senales.dart';

class ResumenCarga {
  int senales = 0;
  int lexico = 0;
  int reglas = 0;
  final List<String> errores = [];

  int get correctas => senales + lexico + reglas;

  @override
  String toString() =>
      '$senales señales nuevas, $lexico entradas de léxico, $reglas reglas; '
      '${errores.length} líneas con error.';
}

/// Incorpora archivos de señales o correcciones del manual SIN recompilar.
///
/// Formato (una instrucción por línea, separada por "|" o tabulador):
///   SENAL  | día | voz | transcripción | salida del decodificador
///   LEXICO | concepto | lengua | forma | categoría [| fuente]
///   REGLA  | lengua | clave | valor [| fuente]
///   # comentario
///
/// OJO: el formato real del archivo de la semana 2 aún no se conoce. Si
/// llega distinto, se adapta SOLO este archivo.
class CargadorArchivos {
  final RepositorioSenales _senales;
  final RepositorioLexico _lexico;
  final RepositorioReglas _reglas;

  CargadorArchivos(this._senales, this._lexico, this._reglas);

  ResumenCarga cargar(String ruta, DateTime fecha) {
    final nombre = ruta.split(Platform.pathSeparator).last;
    final resumen = ResumenCarga();
    final lineas = File(ruta).readAsLinesSync(encoding: utf8);

    for (var n = 0; n < lineas.length; n++) {
      final linea = lineas[n].trim();
      if (linea.isEmpty || linea.startsWith('#')) continue;

      final campos = (linea.contains('|') ? linea.split('|') : linea.split('\t'))
          .map((c) => c.trim())
          .toList();
      final fuentePorDefecto = '$nombre, línea ${n + 1}';

      switch (campos.first.toUpperCase()) {
        case 'SENAL' when campos.length >= 5:
          final dia = int.tryParse(campos[1]);
          if (dia == null) {
            resumen.errores.add('Línea ${n + 1}: día inválido "${campos[1]}"');
          } else if (_senales.guardar(
              Senal(dia, campos[2], campos[3], campos[4]), nombre, fecha)) {
            resumen.senales++;
          }
        case 'LEXICO' when campos.length >= 5:
          _lexico.registrar(
            concepto: campos[1].toUpperCase(),
            lengua: campos[2].toLowerCase(),
            forma: campos[3],
            categoria: campos[4],
            fuente: campos.length > 5 ? campos[5] : fuentePorDefecto,
            desde: fecha,
          );
          resumen.lexico++;
        case 'REGLA' when campos.length >= 4:
          _reglas.registrar(campos[1].toLowerCase(), campos[2], campos[3],
              campos.length > 4 ? campos[4] : fuentePorDefecto, fecha);
          resumen.reglas++;
        default:
          resumen.errores.add('Línea ${n + 1}: formato no reconocido → "$linea"');
      }
    }

    _senales.registrarCarga(
        nombre, fecha, resumen.correctas, resumen.errores.length);
    return resumen;
  }
}
