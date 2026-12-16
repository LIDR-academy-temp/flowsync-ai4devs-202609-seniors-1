# Comparación con y sin harness

Mismo ticket (KAN-4, «Implementar login en el frontend»), mismo modelo (Opus 5.5). Se comparan los dos planes, sin aplicarlos.

| | Con harness (`/priority-ticket`) | Sin harness (instrucción a mano) |
|---|---|---|
| Archivos que propone crear o modificar (sin contar borrados ni los que genera shadcn) | 16 | 13 |
| Convenciones respetadas | Plan de Git según las reglas: rama nueva, `git add` solo de lo tocado, nunca desktop.ini, `/commit`, PR con `gh` y revisor. Backend sin tocar. Cuenta con el hook de formateo. | Backend sin tocar. |
| Convenciones no respetadas o ausentes | Ninguna vista en el plan (no se aplicó). | No menciona rama, commit, PR ni revisión: no había ninguna regla escrita. |
| Detecta `passwordConfirmation` (no está en el ticket) | Sí | Sí, y cita el validador del backend |
| Intervenciones mías | Lancé `/priority-ticket` y no aprobé el plan. | Escribí la instrucción a mano y no aprobé el plan. |
| Qué arreglaría a mano antes de enseñarlo | Añadir `.env.example` y comprobar la respuesta real de la API. | Añadir el proceso de Git y revisión, y traducir los mensajes de error. |

## Parte B

1. Hasta qué pieza llegué y cuál me costó más de lo esperado: monté el harness completo y lo ejecuté con el ticket. Lo que más me costó fue conectar y autorizar Atlassian (MCP). y que jabia mcp obsoleto
2. Primera diferencia que vi entre las dos salidas y en qué me fijé: con harness el plan incluye el proceso (rama, commit, PR y revisor). Me fijé en qué pasaba además del código.
3. Algo que dejé escrito en el harness y que el agente no cumplió: no vi incumplimientos en el plan. Como no se aplicó, el hook, `/commit` y el revisor quedan sin comprobar.
