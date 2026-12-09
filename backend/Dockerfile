# Imagen de la API de FlowSync, en dos etapas.
#
# Se construye y se arranca desde el Makefile de la raíz (`make image`,
# `make image-run`, `make image-stop`). El contexto es `backend/`, y lo que no
# entra en él lo decide `backend/.dockerignore`.
#
# Node 24 en las dos etapas: es la línea que exige el proyecto (`@adonisjs/core`,
# `@adonisjs/lucid` y `@adonisjs/assembler` declaran `node >=24.0.0`) y la misma
# que usa el workflow de OpenAPI. Las dos son Alpine a propósito: las
# dependencias de producción se instalan en la primera y viajan tal cual a la
# segunda, así que tienen que compartir libc (musl) para que cualquier módulo
# nativo que llegue a entrar funcione al otro lado.
#
# Ninguna variable de entorno lleva valor aquí: la configuración (APP_KEY, DB_*,
# NODE_ENV…) entra al arrancar el contenedor, no al construir la imagen. Así la
# misma imagen sirve para cualquier entorno y no lleva ningún secreto dentro.

# ---------------------------------------------------------------------------
# construcción
# ---------------------------------------------------------------------------

FROM node:24-alpine AS build

WORKDIR /app

# Primero solo los manifiestos: mientras no cambien, Docker reutiliza la capa del
# `npm ci` y no reinstala nada aunque cambie el código.
COPY package.json package-lock.json ./

# Todas las dependencias, también las de desarrollo: hacen falta para compilar
# (`@adonisjs/assembler`, TypeScript).
RUN npm ci

COPY . .

# `node ace build` compila a `build/` y deja allí una copia de package.json y
# package-lock.json. Dentro de `build/` se instalan solo las de producción: es
# lo que propone el propio assembler (`npm ci --omit="dev"`) y el resultado es
# la carpeta completa que viaja a la etapa final.
RUN npm run build \
  && cd build \
  && npm ci --omit=dev

# ---------------------------------------------------------------------------
# final
# ---------------------------------------------------------------------------

FROM node:24-alpine

WORKDIR /app

# Solo lo compilado, con sus dependencias de producción. Ni el código fuente en
# TypeScript, ni las dependencias de desarrollo, ni la caché de npm de la etapa
# anterior. Los ficheros quedan de root: el proceso los lee, no los modifica.
COPY --from=build /app/build ./

# Usuario sin privilegios que ya trae la imagen oficial de Node (uid 1000).
USER node

EXPOSE 3333

# Node directamente, sin `npm start` delante: así el SIGTERM de `docker stop`
# llega al servidor, que lo escucha en bin/server.ts y cierra limpio.
CMD ["node", "bin/server.js"]
