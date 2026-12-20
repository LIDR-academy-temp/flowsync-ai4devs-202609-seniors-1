# Prompts 

# Inicialico Prompts Marcos Benavent Colomo 19-12-2026
## Prompt 1

```text
Lee las reglas de proceso de `CLAUDE.md` y contrástalas contra los últimos 15 commits de este repositorio y el estado actual del árbol. Para cada regla, una fila: qué dice, qué evidencia has mirado, y si se ha cumplido, no se ha cumplido, o no se puede comprobar desde el historial. Usa solo lo que puedas verificar con comandos de git y leyendo archivos: si una regla no deja rastro comprobable, dilo en vez de suponer. No cambies ningún archivo: esto es una auditoría, no un arreglo.
```

- **Modelo:** Sonnet
- **Herramienta:** Claude Code
- **Qué salió:** Tabla de 5 reglas, pero mezcló mis commits de prueba (`41d8aa5`, `8d842d6`, este último con reflog) con los del curso, y faltaba la columna «qué harías con ella».

## Prompt 2

```text
Repite la auditoría limitándote a los 15 últimos commits de `upstream/s5/start` (`git log upstream/s5/start -15`). Ignora los commits de la rama `auditoria-mb` y no uses el reflog. Una fila por regla de proceso de `CLAUDE.md`, con estas columnas: qué pide la regla (una frase), qué has revisado (comando o archivo), veredicto (se cumple, no se cumple, o no se puede comprobar con la información disponible), evidencia (una línea) y qué harías con ella (dejarla, borrarla o convertirla en una comprobación automática). No cambies ningún archivo.
```

- **Modelo:** Sonnet
- **Herramienta:** Claude Code
- **Qué salió:** Funcionó: solo commits de `upstream/s5/start` (de `a3bb962` a `b955a72`) y las cinco columnas. Comprobé a mano la fila 3 con `git show --stat cbe9617`.