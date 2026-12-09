# FlowSync API — imagen de producción en dos etapas.
# La configuración (APP_KEY, DB_*, HOST...) NO se hornea aquí: entra al arrancar el
# contenedor (--env-file / -e). Ningún .env viaja a la imagen (ver .dockerignore).

# --- Etapa 1: construcción -------------------------------------------------
FROM node:24-alpine AS build
WORKDIR /app

# Primero solo los manifiestos: mientras no cambien, la capa de `npm ci` se reutiliza.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
# `node ace build` deja en build/ la aplicación compilada, con su package.json y su lockfile.
RUN npm run build

# --- Etapa 2: imagen final -------------------------------------------------
FROM node:24-alpine
WORKDIR /app
RUN chown node:node /app

# Sin privilegios desde aquí: lo que se copia y se instala es de `node`.
USER node

# Solo build/: ni el código fuente, ni las dependencias de desarrollo, ni ningún .env.
COPY --from=build --chown=node:node /app/build ./

# Dependencias de producción dentro de build/, como documenta AdonisJS para desplegar.
RUN npm ci --omit=dev && npm cache clean --force

EXPOSE 3333
CMD ["node", "bin/server.js"]
