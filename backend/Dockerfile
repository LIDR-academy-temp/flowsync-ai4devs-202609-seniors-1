# Imagen de la API de FlowSync, en dos etapas.
# Ninguna variable de entorno lleva valor aquí: la configuración entra al
# arrancar el contenedor (docker run --env-file / -e), no al construirlo.

# --- Construcción: todas las dependencias y la aplicación compilada en build/ ---
FROM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

# --- Final: solo build/ y las dependencias de producción ---
FROM node:24-alpine AS final
RUN mkdir /app && chown node:node /app
WORKDIR /app
USER node
# `node ace build` deja en build/ también package.json y el lockfile.
COPY --from=build --chown=node:node /app/build ./
RUN npm ci --omit=dev
EXPOSE 3333
CMD ["node", "bin/server.js"]
