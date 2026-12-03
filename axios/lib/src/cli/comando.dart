import '../aplicacion/contenedor.dart';

/// Contrato de cada orden de la línea de comandos.
/// Agregar una orden = crear una clase nueva, sin tocar las demás.
abstract interface class Comando {
  String get nombre;
  String get uso;
  String get descripcion;

  /// Devuelve el código de salida del proceso (0 = bien).
  int ejecutar(List<String> argumentos, Contenedor contenedor);
}
