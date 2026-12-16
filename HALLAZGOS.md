# Hallazgos

Las tres líneas del ejercicio, con lo que medí y no con lo que suponía.

## 1. Cuántas trazas y dónde se fue el tiempo

**11 trazas** del servicio `flowsync-api`, tras registrarme, crear dos tareas y cambiarle el estado
a una. La más lenta es **`POST /api/v1/auth/signup`, con 1.641 ms**.

Y lo interesante es dónde **no** se fue el tiempo. Los tramos de base de datos de esa misma traza:

```
 1641,5 ms  POST /api/v1/auth/signup
   20,3 ms  pg.connect
    3,3 ms  pg.query:SELECT flowsync
    3,3 ms  pg.query:SELECT flowsync
    7,2 ms  pg.query:INSERT flowsync
    5,5 ms  pg.query:INSERT flowsync
    4,4 ms  select flowsync.users
    7,6 ms  insert flowsync.users
    5,8 ms  insert flowsync.auth_access_tokens
```

**Todas las consultas juntas suman 57,4 ms: el 3,5 % del total.** El **96,5 % restante está dentro
de la petición y no tiene ningún tramo propio.**

La explicación plausible está en `backend/config/hash.ts`: el proyecto hashea con **`scrypt`**, que
es *memory-hard* y gasta CPU a propósito. Encaja con el segundo y medio, y con que las otras diez
trazas —`GET /api/v1/tasks`, `POST /api/v1/tasks`, `PATCH /api/v1/tasks/:id/status`— se muevan entre
**39 y 733 ms**.

> **Pero es una hipótesis, y el hallazgo es justamente ése: la traza me dice con precisión dónde el
> tiempo NO está, y lo que queda es un hueco sin tramo porque nadie instrumentó ese trozo.** La
> auto instrumentación cubre el servidor y la base de datos; **el trabajo propio de la aplicación no
> aparece hasta que alguien lo nombra.** Una media habría dicho «unos 300 ms» y no habría dicho
> nada de esto.

## 2. Qué cambié para que llegaran

**Dos cosas, y ninguna es la que el enunciado anticipaba.**

**La primera, de entorno, y es la que costó.** El endpoint que deja configurado el instalador,
`http://localhost:4318`, **no llega al destino en esta máquina** — y no por el 4317 contra el 4318,
que estaba bien puesto desde el principio. El servicio `observability` publica en `127.0.0.1`
*dentro de la máquina virtual*, y **el reenvío de `localhost` de WSL no publica los puertos de los
contenedores** (sí los de un proceso normal de la VM). Con `localhost:4318` no hay error: **no llega
nada y no se entera nadie**, que es exactamente el síntoma que la lección describe como el peor
posible. Se resolvió apuntando a la IP de la máquina virtual, con un relay delante, en
`backend/.env` — que está ignorado y así sigue.

**La segunda, del propio proyecto.** `node ace add @adonisjs/otel` marca `APP_NAME`, `APP_VERSION` y
`APP_ENV` como **obligatorias** en la validación de arranque. El enunciado avisa de que hay que
añadirlas a los tres ficheros de entorno; el agente eligió otra salida: **dejarlas opcionales en
`start/env.ts`, con sus valores por defecto en `config/otel.ts`**. Cubre lo mismo y además arregla
algo que añadirlas a `.env.test` no habría arreglado: **los workflows de integración continua
tampoco las tienen**, y se habrían caído igual.

**Y una tercera cosa que no cambié yo, sino el agente, sin que nadie se lo pidiera.** Por defecto el
paquete **mete en cada traza el correo de quien está autenticado**. Lo cambió para que viaje
**sólo su identificador**, y encendió la instrumentación de Postgres mandando el texto de la
consulta con `$1, $2…` **en vez de los valores**. Es literalmente el aviso de la primera lección
—*«mete dentro datos que no deberían salir de la máquina»*— aplicado antes de que yo lo viera. Lo
comprobé: **el correo del login no aparece en la traza.**

> Y un apunte del camino: **el hook de datos del proyecto bloqueó el commit** por un correo real que
> venía dentro de un aviso de deprecación de `glob`, en `package-lock.json`. El agente lo sustituyó
> por uno de `example.com` **sin desactivar el hook**, y dejó la línea en el registro de bloqueos.

## 3. Cuánto presupuesto de error me salió

**200 peticiones malas** en la ventana de 28 días: el 1 % de las 20.000 supuestas. **Unas 7 al día**
a ritmo constante.

**Me parece poco, y el número que lo explica es el de la primera línea.** El objetivo exige
contestar en **menos de 500 ms**, y la traza más lenta que generé yo, sin carga ninguna y en
local, **tardó 1.641 ms**. Es un registro y no una ruta de `/api/v1/tasks`, así que no cuenta para
este indicador — *pero los dos `GET /api/v1/tasks` de la primera carga tardaron 733 y 721 ms, y
ésos sí contarían*. **Dos peticiones de once ya se habrían comido el presupuesto de un día entero.**

La lectura honesta es que **el umbral de 500 ms está puesto antes de saber cuánto tarda esto de
verdad**, y que medir primero y elegir el número después es el orden correcto. Para un mes de uso
real de este proyecto —un gestor de tareas de equipo, sin picos— **200 fallos sí sería holgado; lo
que no está claro es que el límite de tiempo sea alcanzable**, y eso no se arregla subiendo el
presupuesto sino mirando dónde se va ese 96,5 % sin tramo.

**Mis dos dudas**, las dos heredadas de escribir el objetivo:

1. **La ventana de observación del ritmo de gasto** no estaba entre los números del enunciado, así
   que quedó pendiente en el documento. Con 20.000 peticiones en 28 días entran **unas 30 por
   hora**: si el periodo fuera de una hora, **una sola petición mala ya pasa del 1 %** y dispara la
   alerta. Más largo avisa más tarde. *Ese número decide si la alerta sirve o se apaga.*
2. **La retención del destino contra la ventana de 28 días.** Si el destino guarda las trazas menos
   tiempo del que dura la ventana, **el recuento no puede salir de buscar trazas**: tiene que salir
   de contadores derivados de esos mismos tramos. Es la columna de retención de la lección 2,
   aplicada a mi propio objetivo.
