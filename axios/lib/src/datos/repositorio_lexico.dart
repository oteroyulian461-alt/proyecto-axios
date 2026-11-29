import 'package:sqlite3/sqlite3.dart';

/// Una fila de la tabla `lexico`.
class EntradaLexico {
  final String concepto;
  final String lengua;
  final String forma;
  final String categoria;
  final String fuente;
  final String vigenteDesde;
  final String? vigenteHasta;

  const EntradaLexico({
    required this.concepto,
    required this.lengua,
    required this.forma,
    required this.categoria,
    required this.fuente,
    required this.vigenteDesde,
    this.vigenteHasta,
  });

  /// Convierte una fila de SQLite en un objeto EntradaLexico.
  factory EntradaLexico.desdeFila(Row f) => EntradaLexico(
        concepto: f['concepto'] as String,
        lengua: f['lengua'] as String,
        forma: f['forma'] as String,
        categoria: f['categoria'] as String,
        fuente: f['fuente'] as String,
        vigenteDesde: f['vigente_desde'] as String,
        vigenteHasta: f['vigente_hasta'] as String?,
      );
}

/// Léxico de Kethari y Ozh **con versiones**.
///
/// Una corrección nunca borra la fila vieja: le pone `vigente_hasta` e
/// inserta la nueva. Así se puede responder "qué se creía que significaba
/// cada palabra" en cualquier fecha.
class RepositorioLexico {
  final Database _db;

  RepositorioLexico(this._db);

  static const _vigenteEn =
      'vigente_desde <= ? AND (vigente_hasta IS NULL OR vigente_hasta > ?)';

  /// Forma de un concepto en una lengua, tal como se conocía en [en].
  /// Ej.: formaDe('NAVE', 'ozh', hoy) → 'gor'. Devuelve null si no existe.
  String? formaDe(String concepto, String lengua, DateTime en) {
    final f = en.toIso8601String();
    final filas = _db.select(
      'SELECT forma FROM lexico WHERE concepto = ? AND lengua = ? AND $_vigenteEn '
      'ORDER BY vigente_desde DESC LIMIT 1',
      [concepto, lengua, f, f],
    );
    return filas.isEmpty ? null : filas.first['forma'] as String;
  }

  /// Todo el léxico vigente de una lengua en una fecha (para los validadores).
  List<EntradaLexico> vigentes(String lengua, DateTime en) {
    final f = en.toIso8601String();
    return _db
        .select('SELECT * FROM lexico WHERE lengua = ? AND $_vigenteEn',
            [lengua, f, f])
        .map(EntradaLexico.desdeFila)
        .toList();
  }

  /// Conceptos que alguna vez se escribieron con esa forma.
  /// Ej.: conceptosConForma('ʔenka') → {NOSOTROS_INCL, NOSOTROS_EXCL}.
  Set<String> conceptosConForma(String forma) => _db
      .select('SELECT DISTINCT concepto FROM lexico WHERE forma = ?', [forma])
      .map((f) => f['concepto'] as String)
      .toSet();

  /// Todas las versiones de un concepto, en todas las lenguas.
  List<EntradaLexico> historialDeConcepto(String concepto) => _db
      .select(
          'SELECT * FROM lexico WHERE concepto = ? ORDER BY lengua, vigente_desde',
          [concepto])
      .map(EntradaLexico.desdeFila)
      .toList();

  /// Agrega una palabra o corrige una existente (cierra la versión anterior).
  void registrar({
    required String concepto,
    required String lengua,
    required String forma,
    required String categoria,
    required String fuente,
    required DateTime desde,
  }) {
    final f = desde.toIso8601String();
    _db.execute(
      'UPDATE lexico SET vigente_hasta = ? '
      'WHERE concepto = ? AND lengua = ? AND vigente_hasta IS NULL',
      [f, concepto, lengua],
    );
    _db.execute(
      'INSERT INTO lexico (concepto, lengua, forma, categoria, fuente, vigente_desde) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      [concepto, lengua, forma, categoria, fuente, f],
    );
  }
}
