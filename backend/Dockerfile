# syntax=docker/dockerfile:1

# ---------------------------------------------------------------------------
# Etapa de construcción: Node 24 (la línea que exige el proyecto), todas las
# dependencias y `npm run build`, que deja la app compilada en build/.
# ---------------------------------------------------------------------------
FROM node:24-alpine AS build
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .
RUN npm run build

# ---------------------------------------------------------------------------
# Etapa final: solo build/ con sus dependencias de producción (así documenta
# AdonisJS el despliegue: npm ci --omit=dev dentro de build). Sin código
# fuente, sin devDependencies, sin .env.
#
# No lleva ENV con valores: la configuración se pasa al arrancar el contenedor
# (--env-file / -e), nunca al construir la imagen.
# ---------------------------------------------------------------------------
FROM node:24-alpine AS final
WORKDIR /app

COPY --from=build --chown=node:node /app/build ./

# El WORKDIR lo crea root; se cede al usuario sin privilegios antes de instalar.
RUN chown node:node /app
USER node

RUN npm ci --omit=dev && npm cache clean --force

EXPOSE 3333
CMD ["node", "bin/server.js"]
