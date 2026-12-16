# Prompts

Aquí van **todos los prompts que lanzaste** para hacer el ejercicio, en el orden en que los
lanzaste, con el modelo y la herramienta de cada uno.

Esto no es papeleo. Lo que se revisa es **cómo pediste las cosas**, no solo lo que salió: un
resultado flojo con un prompt bueno y un resultado flojo con un prompt vago necesitan feedback
distinto, y sin este archivo no se distinguen.

## Cómo rellenarlo

- Un apartado `## Prompt N` por cada prompt.
- **Pega el prompt tal cual lo lanzaste**, dentro del bloque de código, aunque ocupe diez líneas
  y aunque tenga faltas. No lo reescribas para que quede bien: el que arreglaste mentalmente
  después no es el que lanzaste.
- Incluye también los que **no funcionaron**. Suelen ser los más útiles de leer.
- `Modelo` y `Herramienta` en todos. Si cambiaste de una a otra a mitad, se nota aquí.

Borra el ejemplo de abajo cuando escribas el primero.

---

## Prompt 1

**Modelo:** Opus 5.5 xHigh
**Herramienta:** Claude Code

```
No hagas nada en git si no te lo pido. Instrumenta el backend de este proyecto con el paquete oficial añade a compose.yaml un servicio llamado observability con la imagen grafana/otel-lgtm, publicando el 3000 (la interfaz), el 4317 y el 4318 (la recepción). Ten presente que el nombre del servicio es importante: docker compose up -d observability es lo que lo levanta solo a él, sin tocar las bases de datos
```

**Qué salió:** (opcional, una línea) Indica que al ser una tarea de backend, sigue la skill backend-feature que exige el repo, tambien que las trazas y el import dinámico de bin/server.ts condicionan el diseño, así que las revisa en el paquete y en la configuración de la imagen. Propone un plan con 7 pasos, que acepto:
1. Puertos solo en 127.0.0.1, como db: Grafana entra con admin/admin.
2. Versión fija 0.43.0, la misma que ya tienes descargada como latest.
3. Trazas también en los logs del contenedor. Por defecto LGTM no las escribe y el recuento de HALLAZGOS.md daría 0. Se arregla con dos variables; lo he probado en un contenedor desechable.
4. Consultas SQL por knex. El paquete trae pg desactivado, pero knex, que es lo que usa Lucid, queda activo.
5. Sin datos de usuario en las trazas (userContext: false): el paquete está preparado para añadir el correo.
6. Sin endpoint configurado, el SDK no arranca. Si no, en producción intentaría enviar a un localhost:4318 que no existe.
7. Añadir las tres variables a .railway/railway.ts. Pasan a ser obligatorias y sin ellas fallaría el próximo despliegue.



## Prompt 2

**Modelo:** Opus 5.5 xHigh
**Herramienta:** Claude Code

```
Escribe el SLO de /api/v1/tasks en docs/slo/api.md, con estos números y no otros:
- el indicador (Service Level Indicator, SLI): la fracción de peticiones a esas rutas contestadas con un código menor de 500 y en menos de 500 milisegundos;
- el objetivo: el 99% de esa fracción, sobre una ventana móvil de 28 días;
- el presupuesto de error en peticiones, no solo en porcentaje, calculado para un volumen supuesto de 20.000 peticiones en la ventana.

```

**Qué salió:** Indica que antes de escribirlo saca de la aplicación la lista real de rutas que entran, y mira si la instrumentación guarda los tres datos que necesita el indicador. Escribe el fichero




