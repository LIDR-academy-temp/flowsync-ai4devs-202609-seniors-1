# Trazabilidad: «Lo que cada tarea muestra de su responsable»

Fuente: `openspec/specs/tasks/spec.md` (líneas 97-114) · Pruebas revisadas: `backend/tests/`

Scenarios en el requisito: 3 · Cubiertos: 0

| Scenario | Test que lo cubre | Estado | Qué te faltó |
|---|---|---|---|
| Responsable identificable | | No cubierto | Ningún test obtiene una tarea (`GET /api/v1/tasks/:id` ni la lista) ni comprueba que `assignee` traiga nombre e iniciales. |
| La tarea no filtra datos de cuenta | | No cubierto | Ningún test comprueba que `assignee` omita el email y otros datos de acceso, ni en tarea suelta ni en lista. |
| Responsable sin nombre | | No cubierto | Ningún test obtiene una tarea con responsable sin nombre (`fullName` nulo, iniciales presentes). |

## Totales por estado

| Estado | Nº |
|---|---|
| Cubierto | 0 |
| No cubierto | 3 |
| No lo sé | 0 |

## Evidencias y limitaciones

- `backend/tests/` contiene solo 4 ficheros de `functional/auth/` (`signup`, `login`, `session`, `initials`) más `bootstrap.ts`. Una búsqueda de `task|tarea|responsable|assignee|owner` en `backend/tests/` no da ninguna coincidencia: no hay ningún test de la capability `tasks`, aunque el backend ya expone `/api/v1/tasks`.
- Los tests más próximos, leídos completos, no cubren estos scenarios porque verifican otra superficie:
  - `Auth | iniciales` (`initials.spec.ts`): comprueba `data.user.initials` en la respuesta de `POST /auth/login`, no el `assignee` de una tarea.
  - `una cuenta puede quedarse sin nombre` (`signup.spec.ts`): comprueba `fullName` nulo en la respuesta de `POST /auth/signup`, no en una tarea.
  - `la contraseña nunca sale en la respuesta` (`signup.spec.ts`): comprueba que la contraseña no sale en el registro, no que el email no salga en `assignee`.
- Alcance: solo se ha comprobado la existencia de tests. No se ha ejecutado la suite ni se ha leído el código de `app/transformers/task_assignee_transformer.ts`; el estado «No cubierto» describe la ausencia de pruebas, no si el comportamiento se cumple.
- No quedan scenarios en «No lo sé»: la ausencia de tests de tareas es verificable.
