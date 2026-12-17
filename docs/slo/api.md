# Objetivo de nivel de servicio de la API de FlowSync

Este documento fija cuánto fallo o lentitud tolera la API de tareas y cuándo hay que avisar a una persona.

## 1. Alcance e indicador (SLI)

**Alcance.** Las peticiones a las rutas bajo `/api/v1/tasks`.

**Indicador.** Una fracción de peticiones buenas sobre peticiones totales:

```
SLI = peticiones buenas / peticiones totales
```

- **Denominador (peticiones totales):** todas las peticiones recibidas en las rutas bajo `/api/v1/tasks`.
- **Numerador (peticiones buenas):** las peticiones de ese conjunto que cumplen **las dos condiciones a la vez**:
  1. respuesta con código HTTP **menor de 500**;
  2. duración **menor de 500 ms**.

**Qué queda fuera del numerador.** Una petición que no cumple alguna de las dos condiciones sigue contando en el denominador, pero no en el numerador. En concreto:

- una respuesta con código HTTP **mayor o igual que 500** queda fuera del numerador, tarde lo que tarde;
- una petición que tarda **500 ms o más** queda fuera del numerador, con el código que devuelva.

Los códigos 4xx (por ejemplo un 404 o un 422 por datos inválidos) no cuentan como fallo: los provoca quien llama, no el servicio.

**De dónde salen los datos.** El cálculo no necesita instrumentación nueva. Usa lo que la instrumentación de OpenTelemetry ya guarda de cada petición: su **ruta**, su **código de respuesta** y su **duración**.

## 2. Objetivo (SLO)

**El 99 % de las peticiones bajo `/api/v1/tasks` deben ser buenas** (fracción definida en el apartado 1), medido sobre una **ventana móvil de 28 días**.

La ventana móvil significa que, en cualquier instante, se miran las peticiones de los **28 días inmediatamente anteriores**. Cada día la ventana avanza un día: entran las peticiones del día nuevo y salen las del día que cumple 28 días. No es un mes natural: no se reinicia el día 1 ni tiene una duración que cambie entre febrero y marzo, y un mal día pesa en el cálculo exactamente 28 días, no hasta el cambio de mes.

## 3. Presupuesto de error

El presupuesto de error es lo que el SLO permite fallar: el 1 % de las peticiones de la ventana.

```
presupuesto = (1 - 0,99) × peticiones totales de la ventana
```

**Volumen supuesto.** Para hacer el cálculo se supone un volumen de **20.000 peticiones durante la ventana de 28 días**. **Ese 20.000 es un volumen supuesto, no una medición real**, y debe sustituirse por el volumen real cuando se conozca.

```
presupuesto = 1 % × 20.000 = 200 peticiones
```

Con ese volumen, en 28 días se pueden permitir **200 peticiones que no cumplan el SLI**. Cada una de esas 200 es una petición que se ha quedado fuera del numerador por **cualquiera** de estas dos vías:

- **por código:** respondió con un HTTP mayor o igual que 500;
- **por duración:** tardó 500 ms o más.

Una petición que incumple las dos cosas (un 500 lento) gasta **una** sola unidad del presupuesto, no dos. Cuando se agotan las 200, el SLO está incumplido.

## 4. Alerta

Hay **una única alerta**, y describe un síntoma que nota quien usa el producto (peticiones de tareas que fallan o van lentas), no una causa interna.

**Condición.** Salta cuando el ritmo al que se consume el presupuesto de error lo agotaría antes de que termine la ventana de 28 días.

Se puede comprobar así:

1. Se toman las peticiones de las **últimas 24 horas** bajo `/api/v1/tasks`.
2. Se calcula la fracción de ellas que **no** cumplen el SLI (código ≥ 500 o duración ≥ 500 ms).
3. Se divide entre 0,01 (el 1 % que permite el SLO). Ese cociente es el **ritmo de consumo**.
4. **La alerta salta si el ritmo de consumo es mayor que 1.**

Por qué ese umbral: un ritmo de 1 significa que se falla justo el 1 % permitido, así que el presupuesto se agota exactamente al cerrar los 28 días. Con un ritmo mayor que 1 se agota **antes** de que termine la ventana.

Ejemplo con el volumen supuesto: 20.000 peticiones en 28 días son unas 714 al día y el presupuesto de 200 equivale a unas 7 peticiones malas al día (200 / 28 ≈ 7,1). Si en las últimas 24 horas hay 14 peticiones malas de 714 (un 1,96 %), el ritmo es 1,96 / 1 ≈ 2: al ritmo de ese día el presupuesto duraría unos 14 días, no 28, y la alerta salta.

No hay más alertas. En particular, no se alerta por causas internas como CPU, memoria o una consulta concreta: si alguna de ellas importa, se notará por este síntoma.

## 5. Fuera del alcance

La **búsqueda de tareas por parecido** queda **fuera de este SLO** porque llama a un proveedor externo: su latencia y sus fallos no dependen de nosotros y mezclarlos aquí consumiría el presupuesto de las rutas normales por causas ajenas. Necesita **un objetivo separado, con su propio presupuesto de error**.
