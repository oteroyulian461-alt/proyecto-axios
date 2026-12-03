# Traductor Axios — español → Kethari / Ozh

Proyecto final de **Procesadores de Lenguaje** (Expediente Axios), desarrollado en **Dart**.

El sistema traduce preguntas escritas en español a dos lenguas alienígenas, **Kethari** y **Ozh**. Cada pregunta pasa por ocho fases: se normaliza, se analiza, se corrige, se representa como un árbol de conceptos, se genera en las dos lenguas y se **vuelve a validar** antes de transmitirse.

Cumple las tres condiciones de Axios:

1. **Ninguna pregunta se pierde:** todas quedan registradas, aprobadas o rechazadas.
2. **No se transmite nada que no se pueda volver a leer:** cada traducción pasa por un validador independiente.
3. **No se inventa nada:** si una palabra no tiene respaldo en el manual o en una señal, la pregunta se rechaza y se explica por qué.

---

## Requisitos

- **Dart SDK 3.3 o superior**
  - Windows: `winget install --id=Google.DartSDK -e`
  - Comprobar: `dart --version`
- **Windows:** si aparece *"Una directiva de Control de aplicaciones bloqueó este archivo"*, hay que desactivar **Control Inteligente de Aplicaciones** en *Seguridad de Windows → Control de aplicaciones y navegador*.
- **PowerShell:** ejecutar `chcp 65001` antes de usar el traductor, para ver bien `ʔ` y `ü`.

---

## Instalación

```powershell
git clone https://github.com/oteroyulian461-alt/proyecto-axios.git
cd proyecto-axios\axios
dart pub get
```

Todos los comandos se ejecutan **dentro de la carpeta `axios`**.

---

## Uso paso a paso

### 1. Crear la base de datos

```powershell
dart run bin\axios.dart iniciar
```

Crea `axios.db` con el manual v0.7 (léxico, reglas, cifras y vocabulario) y las 15 señales de la semana 1.

```
Base de datos lista. 15 señales nuevas, 0 entradas de léxico, 0 reglas; 0 líneas con error.
```

### 2. Traducir una pregunta

```powershell
dart run bin\axios.dart traducir "¿Cuándo llegarán sus naves?"
```

```
Pregunta #1: "¿Cuándo llegarán sus naves?"
Kethari: kom ulesh kumesh vinime ka
Ozh:     venu ʔasur mar gor shavi wem
```

### 3. Ver las 8 fases (modo traza)

```powershell
dart run bin\axios.dart traducir "cuando llegan las nabes" --traza
```

Muestra la salida de cada fase. En este ejemplo se ve al corrector cambiar `nabes → naves`.

### 4. Pregunta rechazada

```powershell
dart run bin\axios.dart traducir "¿Quieren armas?"
```

```
NO SE TRANSMITE. [corrector] No hay respaldo para "armas" ...
```

"armas" no está en el manual ni en ninguna señal, así que no se traduce. La pregunta igual queda registrada.

### 5. Consultar el historial

```powershell
dart run bin\axios.dart historial
dart run bin\axios.dart historial desde 2026-12-01
```

Lista cada pregunta con su fecha, su estado (`aprobada` o `rechazada`), las correcciones aplicadas, las traducciones y el motivo de rechazo.

### 6. Consultar una palabra

```powershell
dart run bin\axios.dart palabra nave
dart run bin\axios.dart palabra hogar en 2026-11-15
```

Muestra el concepto, su forma en Kethari y Ozh, todas sus versiones y las señales donde aparece. Con `en <fecha>` dice qué se creía que significaba ese día.

### 7. Cargar señales nuevas o correcciones del manual

```powershell
dart run bin\axios.dart cargar datos\senales_semana2.txt
```

No hace falta recompilar. Formato del archivo, una instrucción por línea:

```
SENAL  | día | voz | transcripción | salida del decodificador
LEXICO | concepto | lengua | forma | categoría | fuente
REGLA  | lengua | clave | valor | fuente
# las líneas con # son comentarios
```

Una corrección de `LEXICO` **no borra** la palabra anterior: la deja con fecha de fin y agrega la nueva (versiones).

---

## Cómo funciona: las 8 fases

| Fase | Archivo | Qué hace |
|---|---|---|
| 1. Normalizador | `espanol/normalizador.dart` | Minúsculas, quita tildes (conserva la ñ), separa signos y convierte números en letras ("dos mil quince" → 2015) |
| 2. Análisis léxico | `espanol/lexer_espanol.dart` | Autómata finito determinista escrito a mano: divide el texto en tokens con su posición |
| 3. Corrector | `espanol/corrector.dart` | Distancia de Levenshtein; solo corrige palabras desconocidas y nunca adivina |
| 4. Morfología | `espanol/morfologia_verbal.dart` | Identifica infinitivo, persona, número y tiempo del verbo |
| 5. Parser | `espanol/parser_espanol.dart` | Descendente recursivo, fiel a `docs/gramatica_espanol.bnf` |
| 6. Representación intermedia | `modelos/arbol.dart` | Árbol con conceptos (NAVE, VENIR), sin palabras de ninguna lengua |
| 7. Generadores | `alien/generador_kethari.dart`, `alien/generador_ozh.dart` | Escriben la frase según la gramática de cada lengua |
| 8. Validadores | `alien/validador_kethari.dart`, `alien/validador_ozh.dart` | Vuelven a leer la frase con una gramática propia antes de transmitirla |

---

## Estructura del proyecto

```
axios/
├── bin/axios.dart          Punto de entrada (elige la orden)
├── lib/src/
│   ├── modelos/            Token, árbol intermedio, resultados, errores
│   ├── datos/              Repositorios SQLite (único lugar con SQL)
│   ├── espanol/            Fases 1 a 6
│   ├── alien/              Fases 7 y 8 + números en base 6 y base 10
│   ├── aplicacion/         Traductor, cargador de archivos y contenedor
│   └── cli/                Una clase por orden de consola
├── datos/                  Esquema SQL, manual v0.7 y señales (todo el conocimiento lingüístico)
├── docs/                   Gramática BNF y bitácora de decisiones
└── test/                   Pruebas automáticas
```

Cada capa solo usa a la de abajo: `cli → aplicacion → espanol / alien → datos → modelos`.

**El léxico y las reglas no están en el código.** Viven en la base de datos (`datos/manual_v0_7.sql`): sufijos, partículas, orden de palabras, base numérica y decisiones del equipo. El código solo sabe aplicarlas.

---

## Descubrimientos principales

- **Kethari cuenta en base 6:** solo tiene cifras del 0 al 5. `ra-sel` = 2·6 + 3 = 15 y `ti-vo` = 1·6 + 0 = 6, como confirman las señales de los días 3 y 7. Ozh cuenta en base 10.
- **`anul` y `anir` son dos "nosotros":** inclusivo (`an` + `ul`, con ustedes) y exclusivo (`an` + `ir`, sin ustedes). Cuando hablan los gobiernos se usa `anir`.
- **Ozh exige una partícula** después del verbo: `mar` en preguntas y `zi` en afirmaciones.

El detalle de todas las decisiones está en `docs/bitacora.md`.

---

## Pruebas

```powershell
dart test
```

Unas 110 pruebas automáticas: cada fase por separado, los validadores con las 14 señales reales y pares completos pregunta → traducción.

---

## Uso de inteligencia artificial

Se usó inteligencia artificial (Claude, de Anthropic) como apoyo en tres aspectos:

- **Comprensión del problema:** interpretar el enunciado, el manual de decodificación y las señales, por ejemplo para identificar que Kethari cuenta en base 6.
- **Sintaxis de Dart:** resolver dudas del lenguaje y de sus paquetes (`sqlite3`, `test`).
- **Confirmación del flujo de trabajo:** validar el orden de construcción de las fases, el manejo de ramas en Git y la ejecución de las pruebas.

Las decisiones de diseño, el código y las pruebas fueron revisados y ejecutados por el equipo.

