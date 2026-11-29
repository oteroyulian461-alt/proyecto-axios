import 'package:sqlite3/sqlite3.dart';

/// Una pregunta tal como quedó registrada.
class RegistroPregunta {
  final int id;
  final String fecha;
  final String original;
  final String estado;
  final String? correcciones;
  final String? kethari;
  final String? ozh;
  final String? motivo;

  const RegistroPregunta({
    required this.id,
    required this.fecha,
    required this.original,
    required this.estado,
    this.correcciones,
    this.kethari,
    this.ozh,
    this.motivo,
  });
}

/// Historial de preguntas (condición 1: "ninguna pregunta se pierde").
///
/// [registrar] se llama ANTES de procesar; [completar] al final, haya salido
/// bien o mal.
class RepositorioPreguntas {
  final Database _db;

  RepositorioPreguntas(this._db);

  /// Guarda la pregunta con estado "recibida" y devuelve su número (id).
  int registrar(String texto, DateTime fecha) {
    _db.execute(
      'INSERT INTO preguntas (fecha, texto_original, estado) VALUES (?, ?, ?)',
      [fecha.toIso8601String(), texto, 'recibida'],
    );
    return _db.lastInsertRowId;
  }

  /// Completa la fila con todo lo que pasó en la traducción.
  void completar(
    int id, {
    required String estado,
    String? normalizado,
    String? correcciones,
    String? arbol,
    String? kethari,
    String? ozh,
    String? validacionKethari,
    String? validacionOzh,
    String? motivo,
  }) {
    _db.execute(
      'UPDATE preguntas SET texto_normalizado = ?, correcciones = ?, arbol = ?, '
      'kethari = ?, ozh = ?, validacion_kethari = ?, validacion_ozh = ?, '
      'estado = ?, motivo = ? WHERE id = ?',
      [
        normalizado, correcciones, arbol, kethari, ozh, //
        validacionKethari, validacionOzh, estado, motivo, id,
      ],
    );
  }

  /// Todas las preguntas desde una fecha (o todas si no se indica).
  List<RegistroPregunta> historial({DateTime? desde}) => [
        for (final f in _db.select(
          'SELECT * FROM preguntas WHERE fecha >= ? ORDER BY id',
          [(desde ?? DateTime(2000)).toIso8601String()],
        ))
          RegistroPregunta(
            id: f['id'] as int,
            fecha: f['fecha'] as String,
            original: f['texto_original'] as String,
            estado: f['estado'] as String,
            correcciones: f['correcciones'] as String?,
            kethari: f['kethari'] as String?,
            ozh: f['ozh'] as String?,
            motivo: f['motivo'] as String?,
          ),
      ];
}
