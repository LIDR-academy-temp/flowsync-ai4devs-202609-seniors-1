# Llamar a la API desplegada en Railway con curl

Comandos listos para probar a mano la API de FlowSync desplegada en Railway
(`.railway/railway.ts`). Se ejecutan en orden y en la misma terminal: los primeros
guardan en variables la URL base, el token y el id de una tarea, y los siguientes los
usan. Hace falta `jq`.

El contrato completo de cada ruta está en [`openapi.json`](openapi.json), y la API
desplegada sirve su documentación en `$API/api` (interfaz) y `$API/api.json`.

> El dominio es el que Railway generó para el servicio `api`. Si se regenera, cambia
> solo la primera variable.

## Base

```bash
API=https://api-production-01f70331.up.railway.app
```

Comprobación de vida (la misma ruta que usa el healthcheck de Railway):

```bash
curl -s "$API/"
```

## Cuenta

Crear cuenta. Devuelve ya un token, que queda guardado en `TOKEN`:

```bash
TOKEN=$(curl -s -X POST "$API/api/v1/auth/signup" -H 'Content-Type: application/json' -d '{"fullName":"Ana Prueba","email":"ana.prueba@example.com","password":"secreto123","passwordConfirmation":"secreto123"}' | jq -r '.data.token'); echo "$TOKEN"
```

Login, si la cuenta ya existe:

```bash
TOKEN=$(curl -s -X POST "$API/api/v1/auth/login" -H 'Content-Type: application/json' -d '{"email":"ana.prueba@example.com","password":"secreto123"}' | jq -r '.data.token'); echo "$TOKEN"
```

Perfil de la cuenta dueña del token:

```bash
curl -s "$API/api/v1/account/profile" -H "Authorization: Bearer $TOKEN" | jq
```

## Tareas

Crear una tarea. Su id queda guardado en `TASK`:

```bash
TASK=$(curl -s -X POST "$API/api/v1/tasks" -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d '{"title":"Primera tarea en Railway"}' | jq -r '.data.id'); echo "$TASK"
```

Listar todas las tareas:

```bash
curl -s "$API/api/v1/tasks" -H "Authorization: Bearer $TOKEN" | jq
```

Listar filtrando por estado (`pending`, `in_progress` o `done`):

```bash
curl -s "$API/api/v1/tasks?status=pending" -H "Authorization: Bearer $TOKEN" | jq
```

Ver una tarea. `today` es obligatorio: es el día contra el que se decide si está vencida.

```bash
curl -s "$API/api/v1/tasks/$TASK?today=$(date +%F)" -H "Authorization: Bearer $TOKEN" | jq
```

Cambiar el estado:

```bash
curl -s -X PATCH "$API/api/v1/tasks/$TASK/status" -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d '{"status":"in_progress"}' | jq
```

Fijar la fecha de vencimiento (con `"dueDate": null` se quita):

```bash
curl -s -X PUT "$API/api/v1/tasks/$TASK/due-date" -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d "{\"today\":\"$(date +%F)\",\"dueDate\":\"2026-12-31\"}" | jq
```

## Comentarios

Comentar una tarea:

```bash
curl -s -X POST "$API/api/v1/tasks/$TASK/comments" -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' -d '{"body":"Primer comentario"}' | jq
```

Leer el hilo de comentarios:

```bash
curl -s "$API/api/v1/tasks/$TASK/comments" -H "Authorization: Bearer $TOKEN" | jq
```

## Papelera

Borrar una tarea (va a la papelera):

```bash
curl -s -X DELETE "$API/api/v1/tasks/$TASK" -H "Authorization: Bearer $TOKEN" | jq
```

Listar la papelera:

```bash
curl -s "$API/api/v1/tasks/trash" -H "Authorization: Bearer $TOKEN" | jq
```

Restaurar una tarea:

```bash
curl -s -X POST "$API/api/v1/tasks/$TASK/restore" -H "Authorization: Bearer $TOKEN" | jq
```

## Cerrar sesión

```bash
curl -s -X POST "$API/api/v1/account/logout" -H "Authorization: Bearer $TOKEN" | jq
```

## Si algo falla

- **500 en el signup o en cualquier ruta con base de datos:** lo más probable es que
  no se aplicaran las migraciones del pre-deploy. Mira los registros de despliegue del
  servicio `api` en Railway.
- **401:** `TOKEN` está vacío o caducado; vuelve a hacer login.
- **422:** el cuerpo o la query no pasan la validación; la respuesta dice qué campo.
