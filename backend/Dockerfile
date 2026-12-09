# Imagen de la API de FlowSync. Dos etapas: en la primera se compila con todas
# las dependencias; en la segunda solo viaja lo compilado (build/) con las
# dependencias de producción.
#
# Construir desde la raíz del repo: make image (contexto = backend/).
# Ninguna variable de entorno se fija aquí: la configuración entra al arrancar
# el contenedor (ver `make image-run`), y `start/env.ts` la valida al bootear.

# ---------------------------------------------------------------------------
# Etapa 1: compilación
# ---------------------------------------------------------------------------
# Alpine también aquí, para que las dependencias con binario nativo (@swc/core,
# @ast-grep/napi) se resuelvan para musl igual que en la etapa final.
FROM node:24-alpine AS build

WORKDIR /app

# Primero solo los manifiestos: mientras no cambien, la capa de `npm ci` se
# reutiliza de la caché aunque cambie el código.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# `node ace build` compila a build/ y copia allí package.json y
# package-lock.json; no necesita base de datos ni .env.
RUN npm run build

# ---------------------------------------------------------------------------
# Etapa 2: ejecución
# ---------------------------------------------------------------------------
FROM node:24-alpine

WORKDIR /app

# Solo la aplicación compilada. Los ficheros quedan de root y el proceso corre
# como `node`: puede leer su código pero no reescribirlo.
COPY --from=build /app/build ./

# Dependencias de producción, instaladas contra el mismo lockfile. Se vacía la
# caché de npm para que no engorde la capa.
RUN npm ci --omit=dev && npm cache clean --force

# Usuario sin privilegios que ya trae la imagen oficial de Node (uid 1000).
USER node

EXPOSE 3333

CMD ["node", "bin/server.js"]
