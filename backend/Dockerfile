# Imagen de la API de FlowSync. Se construye desde backend/ (`make image`).
#
# Dos etapas:
#   - build: Node 24 con todas las dependencias, compila con `npm run build`
#     (`node ace build`), que deja en build/ el JavaScript, package.json y
#     package-lock.json.
#   - final: Node 24 sobre Alpine, solo build/ y, dentro, las dependencias de
#     producción. Ni código fuente, ni devDependencies, ni ningún .env.
#
# No hay ningún ENV con valor a propósito: la configuración (APP_KEY, DB_*,
# HOST, PORT...) entra al arrancar el contenedor, y start/env.ts la valida.

# ---------------------------------------------------------------------------
# build
# ---------------------------------------------------------------------------
FROM node:24-slim AS build

WORKDIR /app

# Primero solo el manifiesto y el lockfile: si no cambian, Docker reaprovecha
# la capa de `npm ci` aunque cambie el código.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

# ---------------------------------------------------------------------------
# final
# ---------------------------------------------------------------------------
FROM node:24-alpine AS final

WORKDIR /app

# La aplicación compilada queda en propiedad de root y el proceso corre como
# `node`: puede leerla pero no reescribirla. La API no escribe en su propia
# carpeta (los ficheros subidos van al tmp del sistema, /tmp).
COPY --from=build /app/build ./

RUN npm ci --omit=dev && npm cache clean --force

USER node

EXPOSE 3333

CMD ["node", "bin/server.js"]
