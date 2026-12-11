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

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Crea un Dockerfile para generar una imagen de Docker para el api.

Generala en backend/Dockerfile, y debe construirse en dos etapas (multietapa). Tendra dos etapas la de construccion y la final.

Etapa de construccion: 

  npm ci con todas las dependencias
  npm run build, que deja la aplicación compilada en build/.

Etapa final:
  una imagen base de Node 24 lo más pequeña posible, solo build/, y dentro de build/ las dependencias de producción (npm ci --omit=dev).
  No incluias en la imagen ni el código fuente, ni las dependencias de desarrollo, ni ningún .env

El paquete generado debe correr como usuario sin privilegios, expone el 3333 y arranca con node bin/server.js. 

Ninguna variable de entorno con valor dentro del Dockerfile. (Se pasaran las variables al ejecutar el contenedor)

Crea tambien un backend/.dockerignore  para evitar incluir  node_modules, build, tmp y cualquier .env


```

**Qué salió:**  Genera los dos ficheros. 
Advierte que los ficheros son de root y la aplicación corre como el usuario node, así que no puede modificarlos.
Advierte que TypeScript y Japa entran en la imagen aunque son de desarrollo porque dependencias de producción los declaran como dependencias opcionales.


## Prompt 2

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Crea tres atajos en el Makefile de la raíz.

- image: construye la imagen con la etiqueta flowsync-api:local; 
- image-run la arranca en segundo plano con el nombre de contenedor flowsync-api-local, publicando el puerto IMAGE_PORT (por defecto 3334) sobre el 3333 del contenedor, pasándole backend/.env como fichero de entorno y forzando encima tres valores (HOST=0.0.0.0 y DB_HOST=host.docker.internal, porque dentro del contenedor localhost es el propio contenedor, y APP_URL=http://localhost:<IMAGE_PORT>, porque Docker no expande el ${HOST}:${PORT} que ese fichero usa), y termina con un curl -s a la raíz del puerto publicado; 
- image-stop para y borra el contenedor.

Respeta los nombres image, image-run y image-stop para los atajos del makefile.

No ejecutes los atajos del makefile para validar ni probar.

```

**Qué salió:** Indica que ha añadido el  --add-host=host.docker.internal:host-gateway.  Reintentos en el curl de arranque. 
Avisa que es probable que no conecte contra la base de datos porque publica solo en 127.0.0.1, y apunta por IP del puente de Docker.


## Prompt 

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Cuando hago un make image-run no funciona. El log de docker indica Unable to generate routes types file due to the following error. This won't impact the dev-server
  Error: EACCES: permission denied, open '/app/.adonisjs/server/routes.d.ts'
```

**Qué salió:** Detecta problema de permisos, y segundo problema de IP (BBDD se publica como  127.0.0.1 (decisión de INC-0412)) y no es accesible. Propone corregirlo ejecutando con un --network host
Lo deja corregido y funciona.

## Prompt 

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```

Crea en el MakeFile de la raíz un atajo ci-lint. Este atajo debe validar todos los workflows de .github/workflows/ con actionlint sin instalar nada: usa su imagen oficial de Docker, rhysd/actionlint:1.7.12, montando la raíz del repositorio y con -color


Escribe el pipeline del repositorio en .github/workflows/ci.yml
El workflow tendrá 5 trabajos, cada uno responde a una pregunta:

- test: ¿la suite del backend pasa en una máquina limpia? PostgreSQL como contenedor de servicio con la imagen pgvector/pgvector:pg17 publicada en el puerto 54411, que es el que backend/.env.test ya espera (usuario flowsync, contraseña flowsync, base flowsync_test), esperando a que esté sano. Y exactamente make test, el mismo comando que corres en tu máquina; ni un node ace a mano. Las variables que backend/start/env.ts exige y que no están en .env.test van en el entorno del trabajo, como hace openapi.yml.

- image: ¿el artefacto se puede fabricar desde cero? make image. Sin arrancar el contenedor: este trabajo afirma que la imagen se construye, no que arranque, y ese límite tiene que estar escrito en un comentario.

- lint-workflows: ¿los propios archivos del pipeline son válidos? make ci-lint.

- infra-plan: ¿qué cambiaría en la infraestructura si este cambio se fusiona? Solo en pull requests que toquen .railway/**, y solo si el pull request viene del propio repositorio y no de un fork, porque un fork no recibe los secretos. Con la acción oficial railwayapp/config en su versión v1.2.0, command: plan y el token en el secreto RAILWAY_TOKEN, para que el plan se publique como comentario del pull request.

- infra-apply: el mismo plan, con command: apply, solo cuando el pull request se fusiona.


permisos mínimos declarados por trabajo, nunca write-all; cada acción de terceros fijada a su SHA de commit completo (Secure Hash Algorithm, el identificador de un commit), con la etiqueta de versión en un comentario al lado y resuelto por red, no de memoria; test, image y lint-workflows en paralelo; la ejecución anterior cancelada si llega otro push a la misma rama; y el recuento de tests publicado en el resumen de la ejecución, no en un echo que se pierde en el registro.

```

**Qué salió:** Genera atajo y workflow. En el workflow indica que falta el token, pero que al no existir .railway/ no hace nada.
Avisa que ha modificado make test, porque en CI no funcionaria (añade alguna variaion basada en CI=true que github aade a los runners)
Ha validado make ci-lint, y dice que sale a 0 (en blanco). Lo valido manualmente y es cierto.


## Prompt 

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
el paso infra-apply del workflow ci, ¿que hace? ¿Solo publica en comentarios el resultado de railway?
```

**Qué salió:**  Excplica funionamiento

## Prompt 

**Modelo:** Opus 5.5 Medium
**Herramienta:** Claude Code

```
Si infra-apply diera error, ¿se pararía el proceso y el merge de PR, o como ya está hecho quedaria aplicado?

```

**Qué salió:**  Resuelve dudas, indica que no deshace merge.