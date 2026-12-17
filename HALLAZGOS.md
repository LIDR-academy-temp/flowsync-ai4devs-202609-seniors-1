# Hallazgos

## 1. Cuántas trazas y dónde se fue el tiempo

- Llegaron 6 trazas distintas de `flowsync-api`; la más lenta fue `POST /api/v1/tasks` con 126,62 ms, y el tramo que más tiempo consumió fue `update flowsync.auth_access_tokens`, con 71,31 ms.

## 2. Qué cambiaste para que llegaran

- Funcionó a la primera y no tuve que corregir la instrumentación: instalé `@adonisjs/otel`, dejé `import '../otel.js'` como primera línea del servidor, configuré `APP_NAME=flowsync-api` y el endpoint OTLP/HTTP en el puerto 4318, y levanté el servicio `observability` de `compose.yaml`.

## 3. Tu presupuesto de error

- El presupuesto es de 200 peticiones de 20.000 en 28 días (el 1%); me parece poco para un mes de uso real, pero es el que corresponde a un SLO del 99% y obliga a vigilar especialmente los fallos repetidos.
