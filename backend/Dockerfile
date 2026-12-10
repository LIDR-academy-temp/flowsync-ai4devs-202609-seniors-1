# Imagen de la API de FlowSync. Se construye con `make image`, desde la raíz.
#
# Aquí no hay ninguna variable de entorno con valor (ni ENV ni ARG), y es a
# propósito: la configuración entra al arrancar el contenedor, no al construir
# la imagen. `make image-run` es el ejemplo.

# --- Construcción: todas las dependencias, y la aplicación compilada en build/
FROM node:24-slim AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

# --- Dependencias de producción. Va aparte porque la imagen final no trae npm, y
# para que un cambio de código no obligue a reinstalarlas.
#
# `--omit=dev` no basta: deja dentro typescript, pino-pretty o @adonisjs/assembler,
# que son de desarrollo aquí pero también «peer» opcionales de paquetes de
# producción. `--omit=optional` es lo que las saca.
FROM node:24-slim AS deps
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci --omit=dev --omit=optional

# --- Imagen final: solo Node, sin shell ni npm. Es la base de Node 24 con soporte
# más pequeña (54 MB comprimida, frente a 61 de node:24-alpine).
FROM gcr.io/distroless/nodejs24-debian13:nonroot
WORKDIR /app
COPY --from=deps /app/node_modules ./node_modules
COPY --from=build /app/build ./
USER nonroot
EXPOSE 3333
# El ENTRYPOINT de la base ya es `node`: esto ejecuta `node bin/server.js`.
CMD ["bin/server.js"]
