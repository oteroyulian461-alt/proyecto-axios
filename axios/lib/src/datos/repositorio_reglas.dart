import 'package:sqlite3/sqlite3.dart';

/// Reglas gramaticales y cifras de cada lengua (tablas `reglas` y `cifras`).
///
/// El enunciado prohíbe escribir "el léxico o las reglas" en el código:
/// sufijos, partículas, orden de palabras, base numérica y decisiones de la
/// bitácora se leen de aquí. El código solo sabe aplicarlas.
class RepositorioReglas {
  final Database _db;

  RepositorioReglas(this._db);

  /// Condición SQL: la fila estaba vigente en la fecha dada.
  static const _vigenteEn =
      'vigente_desde <= ? AND (vigente_hasta IS NULL OR vigente_hasta > ?)';

  /// Devuelve la regla o null si no existe.
  String? reglaOpcional(String lengua, String clave, {DateTime? en}) {
    final f = (en ?? DateTime.now()).toIso8601String();
    final filas = _db.select(
      'SELECT valor FROM reglas WHERE lengua = ? AND clave = ? AND $_vigenteEn '
      'ORDER BY vigente_desde DESC LIMIT 1',
      [lengua, clave, f, f],
    );
    return filas.isEmpty ? null : filas.first['valor'] as String;
  }

  /// Devuelve la regla; si falta en la BD, lanza un error claro.
  String regla(String lengua, String clave, {DateTime? en}) =>
      reglaOpcional(lengua, clave, en: en) ??
      (throw StateError(
          'Falta la regla "$clave" de "$lengua" en la base de datos.'));

  /// La regla convertida a número (p. ej. base_numerica → 6).
  int entero(String lengua, String clave, {DateTime? en}) =>
      int.parse(regla(lengua, clave, en: en));

  /// La regla separada por comas (p. ej. "zi,mar,tho" → [zi, mar, tho]).
  List<String> lista(String lengua, String clave, {DateTime? en}) =>
      regla(lengua, clave, en: en)
          .split(',')
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();

  /// dígito → palabra, p. ej. {0: 'vo', 1: 'ti', …} para Kethari.
  Map<int, String> cifras(String lengua, {DateTime? en}) {
    final f = (en ?? DateTime.now()).toIso8601String();
    return {
      for (final fila in _db.select(
          'SELECT digito, forma FROM cifras WHERE lengua = ? AND $_vigenteEn',
          [lengua, f, f]))
        fila['digito'] as int: fila['forma'] as String,
    };
  }

  /// Agrega o corrige una regla. La anterior NO se borra: se cierra.
  void registrar(String lengua, String clave, String valor, String fuente,
      DateTime desde) {
    final f = desde.toIso8601String();
    _db.execute(
      'UPDATE reglas SET vigente_hasta = ? '
      'WHERE lengua = ? AND clave = ? AND vigente_hasta IS NULL',
      [f, lengua, clave],
    );
    _db.execute(
      'INSERT INTO reglas (lengua, clave, valor, fuente, vigente_desde) VALUES (?, ?, ?, ?, ?)',
      [lengua, clave, valor, fuente, f],
    );
  }
}
