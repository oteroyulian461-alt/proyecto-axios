import 'package:axios/src/alien/conversor_numeros.dart';
import 'package:axios/src/alien/generador_kethari.dart';
import 'package:axios/src/alien/generador_ozh.dart';
import 'package:axios/src/datos/repositorio_lexico.dart';
import 'package:axios/src/datos/repositorio_reglas.dart';
import 'package:axios/src/modelos/arbol.dart';
import 'package:axios/src/modelos/errores.dart';
import 'package:test/test.dart';

import 'apoyo/bd_prueba.dart';

void main() {
  final bd = bdDePrueba();
  final lexico = RepositorioLexico(bd.conexion);
  final reglas = RepositorioReglas(bd.conexion);
  final numeros = ConversorNumerosAlien(reglas);
  final kethari = GeneradorKethari(lexico, reglas, numeros);
  final ozh = GeneradorOzh(lexico, reglas, numeros);

  const nosotros = Entidad(
      concepto: 'NOSOTROS_EXCL', esPronombre: true, persona: 1, numero: Numero.plural);
  const susNaves = Entidad(
      concepto: 'NAVE',
      numero: Numero.plural,
      posesor: Entidad(concepto: 'USTEDES', esPronombre: true));

  // Ayudante: comprueba la salida en las dos lenguas.
  void ambos(Oracion o, String esperadoK, String esperadoO) {
    expect(kethari.generar(o, fechaPrueba), esperadoK);
    expect(ozh.generar(o, fechaPrueba), esperadoO);
  }

  test('"Queremos paz"', () {
    ambos(
      const Oracion(
          tipo: TipoOracion.afirmativa, predicado: 'QUERER', tiempo: Tiempo.presente,
          sujeto: nosotros, objeto: Entidad(concepto: 'PAZ')),
      'anir parn thal',
      'lom zi ʔenka ilu',
    );
  });

  test('"¿Cuándo llegarán sus naves?"', () {
    ambos(
      const Oracion(
          tipo: TipoOracion.preguntaAbierta, interrogativo: 'CUANDO',
          predicado: 'VENIR', tiempo: Tiempo.futuro, sujeto: susNaves),
      'kom ulesh kumesh vinime ka',
      'venu ʔasur mar gor shavi wem',
    );
  });

  test('"¿Quién envió el mensaje?" (coincide con la señal Kethari del día 6)', () {
    ambos(
      const Oracion(
          tipo: TipoOracion.preguntaAbierta, interrogativo: 'QUIEN',
          predicado: 'ENVIAR', tiempo: Tiempo.pasado,
          objeto: Entidad(concepto: 'MENSAJE')),
      'sem ombra salok ka',
      'ʔoka ʔadra mar vesh wis',
    );
  });

  test('"Vamos a esperar seis ciclos" (base 6 vs base 10)', () {
    ambos(
      const Oracion(
          tipo: TipoOracion.afirmativa, predicado: 'ESPERAR', tiempo: Tiempo.futuro,
          sujeto: nosotros,
          objeto: Entidad(concepto: 'CICLO', numero: Numero.plural, cantidad: 6)),
      'anir ti-vo lunesh tepime',
      'venu bo zi ʔenka sab drüm',
    );
  });

  test('"No vimos sus naves" (negación + pasado)', () {
    ambos(
      const Oracion(
          tipo: TipoOracion.afirmativa, predicado: 'VER', tiempo: Tiempo.pasado,
          negada: true, sujeto: nosotros, objeto: susNaves),
      'anir ulesh kumesh nukorok',
      'ʔoka ne ʔim zi ʔenka gor shavi',
    );
  });

  test('condición 3: un concepto sin respaldo (IR) no se inventa', () {
    const o = Oracion(
        tipo: TipoOracion.preguntaSiNo, predicado: 'IR', tiempo: Tiempo.presente,
        sujeto: Entidad(concepto: 'USTEDES', esPronombre: true));
    expect(() => kethari.generar(o, fechaPrueba),
        throwsA(isA<ErrorTraduccion>()
            .having((e) => e.mensaje, 'mensaje', contains('IR'))));
  });
}
