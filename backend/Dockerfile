# Imagen de la API de FlowSync, en dos etapas.
#
# La configuración entra al arrancar el contenedor (`--env-file`, `-e`), nunca al
# construir: aquí no hay ningún `ENV` con valor, y `.dockerignore` deja fuera
# cualquier `.env`, así que la imagen no lleva ni secretos ni ajustes de un
# entorno concreto.
#
# Se construye y se arranca desde la raíz: `make image`, `make image-run`.

# ---------------------------------------------------------------------------
# Etapa 1: construcción
# ---------------------------------------------------------------------------
# La misma línea de Node que el proyecto (24). Aquí sí hacen falta TODAS las
# dependencias: el compilador de TypeScript y el empaquetador de AdonisJS
# (`@adonisjs/assembler`) son de desarrollo.
FROM node:24-alpine AS build

WORKDIR /app

# Primero solo los manifiestos, para que la capa de `npm ci` se reaproveche
# mientras no cambien las dependencias.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# `node ace build` compila a `build/` y copia allí `package.json` y
# `package-lock.json`. No arranca la aplicación, así que no valida el entorno y
# no necesita ningún `.env`.
RUN npm run build

# ---------------------------------------------------------------------------
# Etapa 2: ejecución
# ---------------------------------------------------------------------------
# La variante alpine es la imagen oficial de Node 24 más pequeña que sigue
# trayendo npm, que hace falta para el `npm ci` de abajo.
FROM node:24-alpine

WORKDIR /app

# SOLO la aplicación compilada: ni el código fuente ni las dependencias de la
# etapa anterior.
COPY --from=build /app/build ./

# Dentro de `build/`, solo las dependencias de producción, como documenta
# AdonisJS su despliegue. La caché de npm no hace falta en la imagen.
RUN npm ci --omit=dev && npm cache clean --force

# El usuario sin privilegios que ya trae la imagen oficial. Los ficheros quedan
# del root: el proceso los puede leer pero no reescribir.
USER node

EXPOSE 3333

CMD ["node", "bin/server.js"]
