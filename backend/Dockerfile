# syntax=docker/dockerfile:1

# Imagen del API de FlowSync (AdonisJS 7). Se construye desde backend/:
#   docker build -t flowsync-api backend
# Las variables de entorno (APP_KEY, DB_*, etc.) se pasan al ejecutar el
# contenedor (--env-file / -e); aquí no se fija ningún valor.

########################################
# Etapa 1: construcción
########################################
FROM node:24-alpine AS build

WORKDIR /app

# Todas las dependencias (también las de desarrollo: TypeScript, assembler...)
COPY package.json package-lock.json ./
RUN npm ci

# Código fuente y compilación: deja la aplicación lista en build/
COPY . .
RUN npm run build

# Dependencias de producción dentro de build/
WORKDIR /app/build
RUN npm ci --omit=dev && npm cache clean --force

########################################
# Etapa 2: final
########################################
FROM node:24-alpine AS final

WORKDIR /app

# Solo build/ (con sus node_modules de producción). Los ficheros quedan de
# root y la aplicación corre como "node", sin permisos para modificarlos.
COPY --from=build /app/build ./

USER node

EXPOSE 3333

CMD ["node", "bin/server.js"]
