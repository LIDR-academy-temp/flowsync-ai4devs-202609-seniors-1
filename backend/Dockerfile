# API de FlowSync empaquetada en Node 24. Se construye desde la raíz con `make image`.
#
# Dos etapas: la primera compila con todas las dependencias (TypeScript, assembler);
# la segunda solo lleva `build/` y sus dependencias de producción. Ningún valor de
# entorno va aquí: la configuración (APP_KEY, DB_*, HOST...) llega al arrancar el
# contenedor, y start/env.ts la valida.

# ---------------------------------------------------------------------------
# Etapa 1: build
# ---------------------------------------------------------------------------
FROM node:24-alpine AS build

WORKDIR /app

# Primero el manifiesto y el lockfile, para que la capa de `npm ci` se reutilice
# mientras no cambien las dependencias.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .
# `node ace build` deja en build/ el JS compilado más package.json y package-lock.json.
RUN npm run build

# ---------------------------------------------------------------------------
# Etapa 2: runtime
# ---------------------------------------------------------------------------
FROM node:24-alpine AS runtime

WORKDIR /app

# Solo la salida del build. Se instala como root y los ficheros quedan de root: el
# proceso, que corre como `node`, puede leerlos pero no modificarlos.
COPY --from=build /app/build ./

RUN npm ci --omit=dev && npm cache clean --force

# Usuario sin privilegios que ya trae la imagen oficial de Node.
USER node

EXPOSE 3333

CMD ["node", "bin/server.js"]
