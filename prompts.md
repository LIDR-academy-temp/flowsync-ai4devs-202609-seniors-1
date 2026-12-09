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

---

## Prompt 1

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
necesito generar `backend/Dockerfile` multietapa y un `backend/.dockerignore` con tres atajos en el Makefile raíz. 

En las etapas:
* Etapa de construcción: la misma linea de Node que exige el proyecto (24), npm ci con todas las dependencias y `npm run build` para dejar la app de AdonisJS compilada en `build`.
* En la etapa final: la imagen de Node 24 lo más pequeña posible, sólo `build` y dentro las dependencias de producción (`npm ci --omit=dev`) que es como el proyecto documenta su despliegue. No deben ir en la imagen final ni el código fuente, ni las dependencias de desarrollo/test ni ningún .env.

Corre como usuario sin privilegios, exponiendo el puerto 3333 y arrancando con `node bin/server.js`. Ninguna variable de entorno con valor dentro del Dockerfile. Se pasan al arrancar y no al construir la imagen.

`.dockerignore` deja fuera `node_modules`, `build`, `tmp` y `.env`

Los tres atajos del Makefile, con estos nombres y no otros: 
* `image construye` la imagen con la etiqueta flowsync-api:local 
* `image-run` la arranca en segundo plano con el nombre de contenedor flowsync-api-local, publicando el puerto IMAGE_PORT (por defecto 3334) sobre el 3333 del contenedor, pasándole backend/.env como fichero de entorno y forzando encima tres valores (HOST=0.0.0.0 y DB_HOST=host.docker.internal, porque dentro del contenedor localhost es el propio contenedor, y APP_URL=http://localhost:<IMAGE_PORT>, porque Docker no expande el ${HOST}:${PORT} que ese fichero usa), y termina con un curl -s a la raíz del puerto publicado 
* image-stop para y borra el contenedor.
```

**Qué salió:** funcionó a la primera. Creó `backend/Dockerfile` (`node:24-alpine`, dos etapas, usuario `node`, sin `ENV`), `backend/.dockerignore` y los tres atajos. Lo comprobó de verdad: `make image` construyó la imagen (382 MB), `make image-run` devolvió `{"hello":"world"}` con el curl, dentro del contenedor no había `.env` ni `eslint`, y `make image-stop` borró el contenedor. Añadió por su cuenta un `sleep 3` antes del curl y `--add-host=host.docker.internal:host-gateway` (necesario en Linux), y lo declaró.

## Prompt 2

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Crea otra regla para el Makefile. `ci-lint` que valide todos los workflows de `.github/workflows/` con actionlint sin instalar nada, sino usando la imagen oficial de Docker `rhysd/actionlint:1.7.12`, montando la raíz del repositorio y con `-color`.
```

**Qué salió:** funcionó a la primera. Añadió `ci-lint` (`docker run --rm -v "$(CURDIR)":/repo -w /repo rhysd/actionlint:1.7.12 -color`) con su entrada en `.PHONY` y en `make help`. Lo ejecutó: descargó la imagen y validó `chromatic.yml`, `openapi.yml` y `revisor.yml` sin avisos, con código de salida 0.

## Prompt 3

**Modelo:** Sonnet 5.5
**Herramienta:** Claude Code

```
Escribe todos los prompts y el resultado de ejecutarlos en el archivo `prompts.md`. Fíjate en el ejemplo que ya viene y reemplazalo con las ejecuciones reales
```

**Qué salió:** este mismo fichero: sustituyó el ejemplo por los tres prompts reales, copiados tal cual, con una línea de resultado cada uno.
