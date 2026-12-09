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

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code (CLI)

```
Vamos a comenzar el módulo 13 del máster AI4Devs Seniors, sobre Docker, CI/CD e infraestructura como código, utilizando el proyecto FlowSync.
Estamos trabajando desde macOS sobre un Mac mini con Apple Silicon M1.
En esta primera fase quiero que prepares completamente el entorno de trabajo. Todavía no debes implementar ninguna funcionalidad del ejercicio.

Instrucciones del repositorio
Lee las instrucciones existentes del proyecto, incluyendo CLAUDE.md, AGENTS.md, hooks, reglas y configuraciones de agentes que resulten aplicables.
Respeta las instrucciones del repositorio durante todo el proceso. No desactives ni eludas los hooks.
Preparación de Git
Localiza el repositorio de FlowSync existente.
Comprueba el estado del directorio de trabajo, las ramas y los remotos.
Conserva todo el trabajo realizado en módulos anteriores.
No elimines ramas, descartes cambios ni sobrescribas trabajo existente.
Comprueba que origin apunta a mi fork y que upstream apunta al repositorio oficial del curso: https://github.com/LIDR-academy-temp/flowsync-ai4devs.git.
Configura upstream si no existe.
Ejecuta git fetch upstream.
Obtén la rama de partida upstream/s13/start.
Crea la rama pipeline-dslo directamente desde upstream/s13/start.
Si alguna de estas ramas ya existe, comprueba su estado antes de reutilizarla.
Verifica que estamos trabajando sobre pipeline-dslo y que parte del commit correcto.
Comprobación del entorno
Comprueba la disponibilidad y el funcionamiento de:
Docker y su daemon.
Docker Compose.
Node.js 24 o superior.
npm.
Make.
Git.
Arquitectura ARM64 de Apple Silicon.
Disponibilidad de los puertos necesarios.

Si falta algún requisito, intenta resolverlo mediante las herramientas ya disponibles en el equipo, evitando instalaciones globales innecesarias y cambios que puedan afectar a otros proyectos.
4. Instalación del proyecto
Analiza el Makefile antes de ejecutar sus comandos.
Prepara el proyecto utilizando los comandos oficiales:

make setup
make db-up
make start

Comprueba que:

El backend responde correctamente en http://localhost:3333.
El frontend está disponible en http://localhost:5173.
PostgreSQL de desarrollo está disponible en el puerto 54410.
PostgreSQL de pruebas está disponible en el puerto 54411.
Las migraciones se han ejecutado correctamente.

Gestiona los procesos de forma que las comprobaciones no bloqueen indefinidamente la sesión.
Una vez comprobado el funcionamiento, puedes detener el backend y el frontend, pero deja levantadas las bases de datos.
5. Establecimiento de la línea base
Ejecuta make test para comprobar la suite completa del backend antes de realizar modificaciones.
Registra:

Número de pruebas ejecutadas.
Número de pruebas correctas.
Número de pruebas fallidas.
Errores encontrados, si los hubiera.

No modifiques el código de aplicación ni los tests para conseguir que pasen.
6. Auditoría inicial del ejercicio
Comprueba la existencia de:

.github/workflows/
.github/workflows/openapi.yml
.github/workflows/revisor.yml
backend/Dockerfile
backend/.dockerignore
.railway/
prompts.md

Lee los workflows existentes para comprender su estructura, estilo, permisos y configuración.
Analiza también:

Makefile.
backend/package.json.
backend/package-lock.json.
backend/start/env.ts.
backend/.env.
backend/.env.test.
Configuración de compilación de AdonisJS.

Enumera los nombres de las variables de entorno existentes, pero no muestres, copies ni registres sus valores secretos.
7. Registro de prompts
Comprueba la plantilla de prompts.md existente y registra este preprompt respetando su formato, indicando la herramienta y el modelo realmente utilizado.
No inventes el identificador del modelo si no puedes determinarlo.
Restricciones

No implementes todavía el Dockerfile.
No implementes el .dockerignore.
No añadas los nuevos comandos al Makefile.
No crees el pipeline CI/CD.
No crees infraestructura de Railway.
No despliegues nada.
No modifiques código de aplicación ni tests.
No publiques secretos.
No hagas push ni abras ningún pull request.
No realices operaciones destructivas.

Resultado esperado
Al finalizar, proporciona un informe que incluya:

Estado de Git, rama actual y commit de partida.
Versiones de las herramientas.
Estado de los servicios y bases de datos.
Resultado completo de la suite de pruebas.
Estado inicial de los archivos relacionados con el ejercicio.
Nombres de las variables de entorno.
Problemas encontrados y acciones realizadas para resolverlos.
Cambios realizados en el repositorio.
Confirmación de si estamos preparados para comenzar la parte A.

Detente al finalizar esta preparación y espera mis siguientes instrucciones.
```

**Qué salió:** preparación hecha sin tocar código; `upstream` apuntaba al repo del cohorte y no a la URL del prompt, el `node` del PATH (node@22) estaba roto y había un `make start` huérfano ocupando 3333/5173.

## Prompt 2

**Modelo:** Claude Opus 5.5 (`claude-opus-5-5`)
**Herramienta:** Claude Code (CLI)

```
Continuamos con el módulo 13 de FlowSync.

Damos por válida la preparación del entorno con las siguientes decisiones:

- Mantén upstream apuntando al repositorio de nuestra cohorte LIDR-academy-temp/flowsync-ai4devs-202609-seniors-1.git.
- Mantén la rama pipeline-dslo y su commit de partida.
- Utiliza Node 24 mediante el PATH local, sin reinstalar Node ni modificar la configuración global.
- No intentes detener el antiguo make start. Registraremos que la comprobación de arranque limpio del backend y frontend queda pendiente por la ocupación de los puertos.
- Conserva las bases de datos de desarrollo y pruebas levantadas.
- Consideramos las 69 pruebas correctas como nuestra línea base.
- Realiza el commit pendiente de la preparación siguiendo las instrucciones de CLAUDE.md y los hooks del repositorio.

Ahora vamos a implementar exclusivamente la parte A del ejercicio: empaquetar la API como una imagen Docker reproducible, ligera y segura.

### 1. Dockerfile

Crea backend/Dockerfile utilizando exactamente dos etapas.

Etapa de construcción:

- Utiliza Node.js 24.
- Instala todas las dependencias mediante npm ci, incluyendo las de desarrollo necesarias para compilar.
- Ejecuta npm run build.
- Utiliza la salida build/ generada por AdonisJS.

Etapa final:

- Utiliza una imagen base ligera de Node.js 24 compatible con las dependencias reales del proyecto.
- Copia únicamente la aplicación compilada contenida en build/.
- Instala dentro de la aplicación compilada exclusivamente las dependencias de producción mediante npm ci --omit=dev.
- No incluyas el código fuente original, las dependencias de desarrollo ni archivos .env.
- Ejecuta la aplicación con un usuario sin privilegios.
- Expón el puerto 3333.
- Utiliza node bin/server.js como comando de arranque.
- No declares ninguna variable de entorno con valor dentro del Dockerfile, ni siquiera NODE_ENV.

Busca un equilibrio entre tamaño, compatibilidad y simplicidad. No introduzcas dependencias del sistema que no estén justificadas por las necesidades reales del proyecto.

### 2. Dockerignore

Crea backend/.dockerignore para excluir, como mínimo:

- node_modules
- build
- tmp
- Todos los archivos .env y sus variantes, incluyendo los que puedan existir en subdirectorios.

Comprueba que no se excluyan archivos necesarios para compilar la aplicación.

### 3. Makefile

Amplía el Makefile de la raíz, respetando su estilo y convenciones existentes, con exactamente estos tres nuevos objetivos:

image:

- Construye la imagen Docker utilizando backend/ como contexto de construcción.
- Etiqueta la imagen como flowsync-api:local.

image-run:

- Arranca la imagen en segundo plano.
- Utiliza flowsync-api-local como nombre del contenedor.
- Publica IMAGE_PORT, cuyo valor por defecto será 3334, sobre el puerto 3333 del contenedor.
- Carga backend/.env mediante --env-file.
- Sobrescribe explícitamente estas tres variables en tiempo de ejecución:
  - HOST=0.0.0.0
  - DB_HOST=host.docker.internal
  - APP_URL=http://localhost:$(IMAGE_PORT)
- Tiene en cuenta que Docker no realiza la expansión de variables del fichero .env como lo hace la aplicación.
- Finaliza ejecutando curl -s contra la raíz del puerto publicado.
- Considera que el arranque del servidor puede no ser instantáneo.

image-stop:

- Detiene y elimina el contenedor flowsync-api-local.

Declara los objetivos como .PHONY e incorpóralos a make help siguiendo las convenciones del proyecto.

### 4. Compatibilidad con el entorno

Nuestro entorno utiliza macOS ARM64 y Docker sobre Colima.

Ten presente esta circunstancia al diseñar la solución, especialmente respecto a la comunicación entre el contenedor y PostgreSQL.

No cambies el valor de DB_HOST exigido por el ejercicio ni introduzcas soluciones específicas de Colima sin evidencias de que sean necesarias. Si detectas un posible problema de compatibilidad, indícalo en el informe.

### 5. Restricciones

- Realiza una única pasada de implementación.
- No ejecutes make image.
- No ejecutes make image-run.
- No ejecutes docker build ni docker run para probar la imagen.
- No ejecutes make image-stop.
- No copies Dockerfiles externos.
- No modifiques código de aplicación, tests, dependencias ni archivos .env.
- No modifiques los workflows existentes.
- No implementes todavía ci.yml.
- No crees infraestructura de Railway.
- No despliegues nada.
- No hagas push ni abras pull requests.
- No incluyas secretos en los archivos ni en tus respuestas.

La construcción y las pruebas de arranque de la imagen las realizaré personalmente, porque sus resultados originales forman parte del ejercicio.

### 6. Documentación

Registra este prompt íntegramente en prompts.md, respetando su plantilla e indicando la herramienta y el modelo realmente utilizado.

Realiza el commit correspondiente siguiendo las instrucciones del repositorio.

### 7. Informe final

Al terminar, proporciona:

- Archivos creados y modificados.
- Dockerfile completo.
- Dockerignore completo.
- Nuevas secciones del Makefile.
- Justificación de las imágenes base elegidas.
- Decisiones técnicas que hayas tomado por iniciativa propia.
- Posibles problemas de compatibilidad.
- Estado de Git y commits realizados.
- Comandos exactos que debo ejecutar manualmente para comprobar el resultado.

Detente después de implementar y documentar esta parte. No realices las pruebas experimentales por mí.
```

**Qué salió:** Dockerfile de dos etapas sobre `node:24-alpine`, `.dockerignore` y `make image` / `image-run` / `image-stop`; sin construir ni arrancar la imagen (lo hace el alumno). Se comprobó en una copia del contexto, sin Docker, que `npm run build` compila sin `.env`.
