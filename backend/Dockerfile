# Imagen de la API de FlowSync. Se construye desde backend/ (make image).
#
# Dos etapas: la primera compila con todas las dependencias; la segunda solo
# lleva build/ y, dentro, las dependencias de producción. Ni el código fuente,
# ni las dependencias de desarrollo, ni ningún .env llegan a la imagen final.
# No hay ninguna variable de entorno con valor: la configuración entra al
# arrancar el contenedor (make image-run), no al construir.

# ---------------------------------------------------------------------------
# Construcción: Node 24, la línea que exige el proyecto
# ---------------------------------------------------------------------------
FROM node:24-alpine AS build

WORKDIR /app

# Primero solo los manifiestos, para que la capa de dependencias se reutilice
# mientras no cambien package.json ni package-lock.json.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# `node ace build` deja la aplicación compilada en build/, con su package.json
# y su package-lock.json.
RUN npm run build

# ---------------------------------------------------------------------------
# Final: Node 24 en su variante más pequeña, solo build/
# ---------------------------------------------------------------------------
FROM node:24-alpine

WORKDIR /app

COPY --from=build /app/build ./

# Dependencias de producción dentro de build/, como documenta AdonisJS para
# desplegar. Se instalan como root y la aplicación corre con otro usuario, así
# que el código y node_modules quedan en solo lectura para ella.
RUN npm ci --omit=dev && npm cache clean --force

# Usuario sin privilegios que ya trae la imagen oficial de Node.
USER node

EXPOSE 3333

CMD ["node", "bin/server.js"]
