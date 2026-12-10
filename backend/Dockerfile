# syntax=docker/dockerfile:1

# ---- Etapa 1: build ----
# Todas las dependencias (incluidas las de desarrollo) y compilación a build/.
FROM node:24-alpine AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

# ---- Etapa 2: producción ----
# Solo el contenido de build/ (código compilado + package.json y lockfile que
# `node ace build` deja dentro) y las dependencias de producción.
FROM node:24-alpine AS production
WORKDIR /app
RUN chown node:node /app

USER node

COPY --from=build --chown=node:node /app/build ./
RUN npm ci --omit=dev && npm cache clean --force

# Sin ENV: la configuración (APP_KEY, DB_*, HOST, PORT, NODE_ENV...) se pasa
# al arrancar el contenedor (`docker run -e ...` / `--env-file`), nunca al construir.
EXPOSE 3333

CMD ["node", "bin/server.js"]
