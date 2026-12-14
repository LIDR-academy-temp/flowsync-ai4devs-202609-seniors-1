# SLO de la API de tareas (`/api/v1/tasks`)

Objetivo de nivel de servicio (SLO) de las rutas de tareas de FlowSync: las del grupo `tasks` de
`backend/start/routes.ts`, que cuelgan de `/api/v1/tasks` (listado, alta, detalle, borrado,
papelera, restauración, estado, vencimiento y comentarios).

La definición es fija. Los umbrales de este documento no se ajustan al medir.

## Qué es una petición buena

Una petición es **buena** cuando cumple las dos condiciones a la vez:

- responde con un código de estado **inferior a 500**, y
- tarda **menos de 500 milisegundos**.

Una respuesta correcta pero lenta es mala, y una rápida con error de servidor también. Un error de
cliente (validación, sin sesión, recurso inexistente) que llega a tiempo es buena: el servicio
respondió bien a una petición incorrecta.

## Indicador (SLI)

```text
        peticiones buenas a las rutas de tareas
SLI = -------------------------------------------
        todas las peticiones a las rutas de tareas
```

Se calcula solo con lo que la instrumentación ya registra de cada petición: la ruta (`http.route`),
el código de estado (`http.response.status_code`) y la duración (`http.server.request.duration`).

- **Denominador:** todas las peticiones cuya ruta es una de las de tareas, sea cual sea su método,
  su código de estado y su duración. La ruta de la búsqueda por similitud no cuenta (ver
  [Lo que queda fuera](#lo-que-queda-fuera)).
- **Numerador:** las peticiones del denominador cuyo código de estado es inferior a 500 **y** cuya
  duración es inferior a 500 milisegundos.

## Objetivo y ventana

Al menos el **99 %** de las peticiones son buenas en una **ventana móvil de 28 días**.

## Presupuesto de error

El objetivo deja que el 1 % de las peticiones de la ventana no sean buenas (100 % − 99 %).

> **Suposición: 20.000 peticiones en la ventana.** Todavía no hay cifras de tráfico real. Este
> volumen es inventado y hay que sustituirlo por el medido en cuanto exista.

```text
presupuesto = 1 % × 20.000 peticiones = 200 peticiones
```

Con ese volumen, hasta **200 peticiones** pueden fallar o ir lentas en los 28 días sin incumplir el
objetivo. Con el volumen real, el presupuesto es el 1 % de las peticiones recibidas en la ventana.

## Alerta

Hay una sola alerta.

**Qué nota quien usa FlowSync:** las tareas fallan o tardan demasiado (el listado no carga, una
tarea nueva no se guarda, un cambio de estado se queda esperando) tan a menudo que, si sigue así,
el margen de fallos de los 28 días se acaba antes de que termine la ventana.

**Cuándo salta:** cuando el ritmo de consumo del presupuesto (_burn rate_) es mayor que 1.

```text
                    fracción de peticiones no buenas
ritmo de consumo = ----------------------------------
                     fracción que permite el objetivo (1 %)
```

Con un ritmo de 1 el presupuesto dura justo los 28 días. Por encima de 1 se agota antes, y eso es
lo que avisa la alerta.

El ritmo se mide sobre las últimas 24 horas. Ese periodo no forma parte de la definición del
objetivo: es un valor de partida, a revisar con tráfico real. Con el volumen supuesto (unas 714
peticiones al día), un periodo de una hora haría saltar la alerta por una sola petición mala; en
24 horas hacen falta más de 7.

La alerta no nombra ninguna causa interna (base de datos, despliegue, memoria). Esas se investigan
después de que salte y no tienen alerta propia en este objetivo.

## Lo que queda fuera

- **La búsqueda de tareas por similitud.** Llama a un proveedor externo, así que su fiabilidad y su
  latencia no dependen solo de FlowSync. No cuenta en este SLI, ni en el numerador ni en el
  denominador, aunque su ruta cuelgue de `/api/v1/tasks`. Necesita su propio SLO, con su propio
  presupuesto. Hoy esa ruta no existe en `backend/start/routes.ts`. Cuando se añada, tiene que
  tener un patrón de ruta propio y no ser un parámetro del listado: la ruta es el único dato de la
  instrumentación que permite separarla.
- **Las rutas que no son de tareas:** registro e inicio de sesión (`/api/v1/auth`), cuenta
  (`/api/v1/account`), `/health` y la documentación (`/api`). Si hay que medirlas, necesitan su
  propio objetivo y su propio presupuesto.
