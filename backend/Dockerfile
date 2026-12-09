# syntax=docker/dockerfile:1
#
# Imagen de la API de FlowSync, en dos etapas.
#
#   - build:   Node 24 con todas las dependencias; `npm run build` (node ace build)
#              deja la aplicación compilada en build/, con su package.json y su lockfile.
#   - runtime: Node 24 en Alpine (la base oficial más pequeña), solo con build/ y,
#              dentro, las dependencias de producción. Así lo documenta AdonisJS.
#
# Ninguna variable de entorno con valor aquí: la configuración (APP_KEY, DB_*, ...)
# entra al arrancar el contenedor (`docker run --env-file ...`), no al construir.
# Ver `make image`, `make image-run` y `make image-stop` en el Makefile de la raíz.

# ---------------------------------------------------------------------------
# build
# ---------------------------------------------------------------------------
FROM node:24-alpine AS build
WORKDIR /app

# Primero solo los manifiestos, para que la capa de dependencias se reutilice
# mientras no cambie el lockfile.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

# ---------------------------------------------------------------------------
# runtime
# ---------------------------------------------------------------------------
FROM node:24-alpine AS runtime
WORKDIR /app

# Solo la aplicación compilada; ni el código fuente ni node_modules de la etapa anterior.
COPY --from=build --chown=node:node /app/build ./

# Dependencias de producción, instaladas dentro de build/ como pide el framework.
RUN npm ci --omit=dev && npm cache clean --force

# Usuario sin privilegios que trae la imagen oficial.
USER node

EXPOSE 3333
CMD ["node", "bin/server.js"]
