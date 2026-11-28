/// Error controlado de cualquier fase del traductor.
///
/// Nunca se pierde: el Traductor lo atrapa, lo guarda como motivo de
/// rechazo en la BD y se lo explica al usuario (condición 1 de Axios).
class ErrorTraduccion implements Exception {
  final String fase;
  final String mensaje;

  const ErrorTraduccion(this.fase, this.mensaje);

  @override
  String toString() => '[$fase] $mensaje';
}