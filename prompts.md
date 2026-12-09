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

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Quiero preparar el backend de FlowSync para ejecutarlo dentro de una imagen Docker, de forma que pueda construirse desde cero y arrancar sin depender de las herramientas instaladas en mi máquina.

Revisa primero cómo está configurado el backend, sus scripts de construcción y arranque, las dependencias y las variables de entorno que necesita.

Necesito que prepares lo siguiente:

1. Un `backend/Dockerfile` multietapa utilizando Node.js 24.
   - La primera etapa debe instalar todas las dependencias con `npm ci` y compilar la aplicación con `npm run build`.
   - La etapa final debe utilizar una imagen de Node.js 24 lo más pequeña posible y contener únicamente la aplicación compilada en `build/` y las dependencias necesarias para producción, instaladas con `npm ci --omit=dev` dentro de esa estructura.
   - La imagen final no debe incluir el código fuente original, las dependencias de desarrollo ni archivos `.env`.
   - El proceso debe ejecutarse con un usuario sin privilegios.
   - Debe exponer el puerto 3333 y arrancar mediante `node bin/server.js`.
   - No incluyas valores de variables de entorno ni secretos en el Dockerfile.

2. Un `backend/.dockerignore` que excluya `node_modules`, `build`, `tmp` y cualquier archivo `.env`, además de otros archivos que no sean necesarios para construir la imagen.

3. Tres comandos nuevos en el `Makefile` de la raíz:
   - `image`: construir la imagen con la etiqueta `flowsync-api:local`.
   - `image-run`: arrancarla en segundo plano con el nombre `flowsync-api-local`, publicando el puerto `IMAGE_PORT` (3334 por defecto) sobre el 3333 del contenedor. Debe cargar `backend/.env` y sobrescribir `HOST=0.0.0.0`, `DB_HOST=host.docker.internal` y `APP_URL=http://localhost:<IMAGE_PORT>`. Al finalizar debe comprobar la respuesta de la raíz de la API mediante `curl -s`.
   - `image-stop`: detener y eliminar el contenedor `flowsync-api-local`.

Mantén el estilo y las convenciones del proyecto. No modifiques código de aplicación, tests ni configuraciones que no sean necesarias para estos tres archivos.

No añadas valores sensibles ni copies archivos `.env` dentro de la imagen.

Cuando termines, explícame cómo has organizado las dos etapas, qué contiene la imagen final y qué archivos has modificado.

De momento no ejecutes la construcción ni arranques el contenedor. Quiero realizar esas comprobaciones en mi máquina y revisar los resultados antes de continuar.
```

**Qué salió:** Se generó un Dockerfile multietapa con Node.js 24 Alpine, un `.dockerignore` para excluir dependencias, archivos temporales y secretos, y tres comandos en el Makefile para construir, arrancar y detener la API; quedó pendiente comprobar la construcción y ejecución reales. La imagen flowsync-api:local se construyó correctamente y ocupa 252 MB. Al arrancarla sin variables de entorno, AdonisJS devolvió EnvValidationException e identificó las 12 variables obligatorias para ejecutar la API. Con la configuración del proyecto, la API arrancó y respondió HTTP 200 con `{"hello":"world"}`. Los logs mostraron un aviso `EACCES` al generar los tipos de rutas, sin impedir el funcionamiento del servidor.

---

## Prompt 2

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Quiero preparar el pipeline de CI de FlowSync para comprobar automáticamente los cambios propuestos al repositorio.

Antes de implementarlo, revisa los workflows existentes en `.github/workflows/`, los comandos del `Makefile` y la configuración del backend para seguir las convenciones del proyecto y no duplicar lógica.

Necesito crear `.github/workflows/ci.yml` con cinco trabajos independientes:

**1. test**

Debe comprobar que los tests del backend funcionan en un entorno limpio.

- Utiliza PostgreSQL como servicio con la imagen `pgvector/pgvector:pg17`.
- Publica el puerto 54411 y configura el usuario `flowsync`, la contraseña `flowsync` y la base de datos `flowsync_test`.
- Espera a que PostgreSQL esté preparado mediante un healthcheck.
- Instala Node.js 24 y las dependencias necesarias.
- Ejecuta exactamente `make test`, reutilizando el mismo comando que utilizo en local.
- Revisa las variables que necesita `backend/start/env.ts` y proporciona las que no estén disponibles en `.env.test`, siguiendo el patrón existente en `openapi.yml`.
- Publica el recuento de tests en el resumen de la ejecución de GitHub Actions, también cuando haya fallos.

**2. image**

Debe comprobar que la imagen Docker del backend puede construirse desde cero ejecutando `make image`.

No debe arrancar el contenedor. Añade un comentario indicando que este trabajo demuestra que la imagen se construye, pero no garantiza que la aplicación arranque correctamente.

**3. lint-workflows**

Debe ejecutar `make ci-lint` para validar los workflows del repositorio.

Añade el target `ci-lint` al Makefile de la raíz, utilizando la imagen oficial `rhysd/actionlint:1.7.12` mediante Docker, montando el repositorio y ejecutando la validación con `-color`, sin instalar actionlint localmente.

**4. infra-plan**

Debe ejecutar un plan de infraestructura únicamente cuando un Pull Request modifique archivos de `.railway/**` y provenga del propio repositorio, no de un fork.

Utiliza la acción oficial `railwayapp/config` versión `v1.2.0`, con `command: plan` y el secreto `RAILWAY_TOKEN`, para publicar el resultado como comentario del Pull Request.

**5. infra-apply**

Debe utilizar la misma acción con `command: apply`, pero únicamente después de fusionar el Pull Request y cumpliendo las condiciones de seguridad necesarias.

**Condiciones generales**

- Los trabajos `test`, `image` y `lint-workflows` deben ejecutarse en paralelo.
- Configura `concurrency` para cancelar ejecuciones anteriores cuando llegue otro push a la misma rama.
- Declara los permisos mínimos necesarios por trabajo, sin utilizar `write-all`.
- Fija las acciones de terceros a SHA completos de commit, indicando la versión correspondiente en un comentario. Consulta las referencias reales; no inventes identificadores.
- No expongas secretos en los logs ni los facilites a ejecuciones procedentes de forks.
- Mantén separados los trabajos que no necesitan secretos de los que sí los requieren.
- No modifiques los workflows existentes salvo que sea imprescindible y esté justificado.
- No crees archivos en `.railway/`, no ejecutes planes reales, no apliques infraestructura ni despliegues nada.

Cuando termines, explícame qué garantiza cada trabajo y qué no garantiza.

Después, revisa la configuración generada y comprueba su validez. Si el entorno no permite ejecutar alguna comprobación, indícalo expresamente en lugar de darla por superada.
```

**Qué salió:** El agente creó `ci.yml` con cinco trabajos para tests, construcción de imagen, validación de workflows y operaciones de infraestructura, y añadió `make ci-lint`. También adaptó `db-up` para CI. La estructura YAML se pudo leer, pero quedaron pendientes la validación con actionlint, la comprobación de los SHA y la ejecución real del pipeline. Ejecuté make ci-lint en local con la imagen Docker rhysd/actionlint:1.7.12 y terminó con código 0, sin detectar errores en los workflows. Queda pendiente comprobar su ejecución real en GitHub Actions y verificar las referencias de las acciones utilizadas.

---

## Prompt 3

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
He ejecutado `make ci-lint` en mi máquina y ha terminado correctamente, con código de salida 0 y sin errores de actionlint.

Antes de cerrar el pipeline, quiero revisar algunos puntos que todavía no hemos podido comprobar.

1. Verifica los SHA completos de las acciones utilizadas (`actions/checkout`, `actions/setup-node` y `railwayapp/config`) contra sus referencias reales en GitHub. Si alguno no corresponde a la versión indicada, corrígelo. No inventes SHA ni des por verificado lo que no puedas contrastar.

2. Revisa el trabajo `test` y comprueba que `make test` puede funcionar en GitHub Actions con el servicio PostgreSQL configurado, sin intentar levantar otro contenedor mediante Docker Compose. Comprueba también las migraciones, las variables de entorno y que la clave de aplicación utilizada para los tests tenga un formato válido.

3. Revisa que el resumen de ejecución recoja correctamente el número de tests que pasan y fallan, incluso cuando la suite termine con errores.

4. Revisa las condiciones de `infra-plan` e `infra-apply`, especialmente que no se utilicen secretos en PR procedentes de forks y que la aplicación de infraestructura esté limitada a cambios fusionados. No amplíes los permisos más de lo necesario.

Mantén los cinco trabajos, los comandos `make test`, `make image` y `make ci-lint`, y la ejecución paralela de los tres primeros.

Limita los cambios a los errores que puedas justificar. No modifiques código de aplicación, no crees `.railway/`, no ejecutes planes ni aplicaciones de infraestructura y no despliegues nada.

Al terminar, diferencia claramente qué has podido verificar, qué has corregido y qué sigue pendiente de comprobar en un runner real. No hagas commit todavía.
```

**Qué salió:** El agente revisó los SHA de las acciones, ajustó el resumen de tests y evitó que las nuevas ejecuciones cancelaran un `infra-apply` en curso. Confirmó las condiciones de CI mediante comprobaciones parciales, quedando pendiente validar el workflow actualizado y ejecutarlo en un runner real. La validación local del pipeline terminó correctamente: make ci-lint devolvió código 0, los 69 tests del backend pasaron y se confirmaron los cinco trabajos de GitHub Actions. Los cambios quedaron guardados en el commit 3a911d7, pendiente de comprobar la ejecución real del workflow en GitHub.

---

## Prompt 4

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```

```

**Qué salió:** ...

---

## Prompt 5

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```

```

**Qué salió:** ...

---