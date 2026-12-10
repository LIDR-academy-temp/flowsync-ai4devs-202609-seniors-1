# Imagen de producción de la API. El contexto de construcción es backend/.
# La configuración entra toda al arrancar el contenedor: aquí no hay ENV.

# Etapa 1: compila con todas las dependencias
FROM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build

# Etapa 2: solo lo compilado y las dependencias de producción
FROM node:24-alpine
WORKDIR /app
# `ace build` deja en build/ su propio package.json y package-lock.json
COPY --from=build /app/build ./
RUN npm ci --omit=dev --legacy-peer-deps && npm cache clean --force
# El código queda de root y el proceso solo puede leerlo
USER node
EXPOSE 3333
CMD ["node", "bin/server.js"]
