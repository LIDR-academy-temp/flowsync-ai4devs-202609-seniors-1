# Imagen de la API de FlowSync. Se construye desde la raíz con `make image`.
#
# Dos etapas: en la primera se compila con todas las dependencias; a la final
# solo llega `build/` con sus dependencias de producción, que es como AdonisJS
# documenta el despliegue. Ni el código fuente, ni las dependencias de
# desarrollo, ni ningún `.env` viajan a la imagen final (ver también
# `.dockerignore`).
#
# No hay ninguna variable de entorno con valor: la configuración entra en tiempo
# de ejecución (`docker run --env-file ...`, `-e ...`), no de construcción.

# ---------------------------------------------------------------------------
# Etapa de construcción
# ---------------------------------------------------------------------------
FROM node:24-alpine AS build

WORKDIR /app

# Primero solo los manifiestos: mientras no cambien, Docker reutiliza la capa
# de `npm ci` aunque cambie el código.
COPY package.json package-lock.json ./
RUN npm ci

COPY . .

# `node ace build` compila a `build/` y copia allí package.json y
# package-lock.json, que la etapa final usa para instalar.
RUN npm run build

# ---------------------------------------------------------------------------
# Etapa final
# ---------------------------------------------------------------------------
FROM node:24-alpine AS runtime

WORKDIR /app

# Los ficheros quedan de root y la aplicación corre como `node`: puede leerlos
# pero no modificarlos.
COPY --from=build /app/build ./

RUN npm ci --omit=dev \
 && npm cache clean --force

# Usuario sin privilegios que ya trae la imagen oficial de Node.
USER node

EXPOSE 3333

CMD ["node", "bin/server.js"]
