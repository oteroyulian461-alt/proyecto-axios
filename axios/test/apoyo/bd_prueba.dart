import 'package:axios/src/aplicacion/contenedor.dart';
import 'package:axios/src/datos/base_datos.dart';

/// Fecha fija para que las pruebas no dependan del día en que se corren.
final fechaPrueba = DateTime(2026, 11, 15);

/// Base de datos en memoria con el esquema y el manual v0.7.
BaseDatos bdDePrueba() => BaseDatos.enMemoria()
  ..ejecutarScript('datos/esquema.sql')
  ..ejecutarScript('datos/manual_v0_7.sql');

/// Sistema completo en memoria: manual v0.7 + señales de la semana 1.
Contenedor contenedorDePrueba() {
  final contenedor = Contenedor(bdDePrueba());
  contenedor.cargador().cargar('datos/senales_semana1.txt', DateTime(2026, 11, 2));
  return contenedor;
}
