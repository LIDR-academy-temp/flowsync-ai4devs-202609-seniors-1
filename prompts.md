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
