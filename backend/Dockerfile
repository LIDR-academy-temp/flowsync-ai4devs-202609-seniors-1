# syntax=docker/dockerfile:1

# FlowSync API — imagen de producción en dos etapas.
# Sin valores de entorno ni secretos: todo llega en tiempo de ejecución
# (`docker run --env-file ...` / `-e`), ver `make image-run` en la raíz.

# ---------------------------------------------------------------------------
# Etapa 1: build. Todas las dependencias (las de desarrollo hacen falta para
# compilar) y `node ace build`, que deja la app compilada en build/ junto con
# su package.json y package-lock.json.
# ---------------------------------------------------------------------------
FROM node:24-alpine AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

# ---------------------------------------------------------------------------
# Etapa 2: runtime. Solo build/ y las dependencias de producción, instaladas
# dentro de esa estructura. Nada del código fuente, de las dependencias de
# desarrollo ni de ficheros .env.
# ---------------------------------------------------------------------------
FROM node:24-alpine AS runtime
WORKDIR /app

COPY --from=build /app/build ./
RUN npm ci --omit=dev && npm cache clean --force

# La imagen de Node trae el usuario `node` (uid 1000), sin privilegios.
USER node

EXPOSE 3333
CMD ["node", "bin/server.js"]
