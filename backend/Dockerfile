# Imagen de la API de FlowSync (AdonisJS 7).
#
# Dos etapas sobre Node 24 Alpine:
#   1. build:   instala todas las dependencias, compila con `node ace build`
#               (deja en build/ el JS compilado, ace.js, package.json y
#               package-lock.json) e instala dentro de build/ solo las de
#               producción, como indica el propio assembler al terminar.
#   2. runtime: copia únicamente build/ y arranca como el usuario `node`.
#
# Ninguna variable de entorno lleva valor aquí: se pasan al arrancar el
# contenedor (ver `make image-run`).

# ---------------------------------------------------------------------------
# Etapa 1: compilación
# ---------------------------------------------------------------------------
FROM node:24-alpine AS build

WORKDIR /app

# Primero solo los manifiestos, para que la capa de dependencias se reutilice
# mientras no cambien.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

# Dependencias de producción dentro de build/, con el package-lock.json que el
# assembler copia ahí.
WORKDIR /app/build
RUN npm ci --omit=dev

# ---------------------------------------------------------------------------
# Etapa 2: ejecución
# ---------------------------------------------------------------------------
FROM node:24-alpine AS runtime

WORKDIR /app

COPY --from=build --chown=node:node /app/build ./

USER node

EXPOSE 3333

CMD ["node", "bin/server.js"]
