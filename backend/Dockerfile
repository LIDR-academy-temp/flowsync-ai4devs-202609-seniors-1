FROM node:24-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build
# Las dependencias de producción se instalan aquí y no en la etapa final para
# que la caché de npm no viaje en la imagen.
WORKDIR /app/build
RUN npm ci --omit=dev
# `ace build` copia package.json y su lockfile con los permisos que traían del
# host; si allí solo los lee su dueño, el usuario sin privilegios no puede.
RUN chmod -R a+rX .

FROM node:24-alpine
WORKDIR /app
COPY --from=build /app/build ./
USER node
EXPOSE 3333
CMD ["node", "bin/server.js"]
