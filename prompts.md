# Prompts

## Ejercicio 4 · Trazabilidad: «Lo que cada tarea muestra de su responsable»

## Prompt 1 · Matriz de trazabilidad

**Modelo:** Sonnet 5.5 (esfuerzo medio)
**Herramienta:** Claude Code

```
Actúa como un ingeniero sénior de QA especializado en verificación de requisitos y trazabilidad.

**Objetivo**

Construir una matriz de trazabilidad que permita identificar si cada scenario del requisito «Lo que cada tarea muestra de su responsable» está cubierto por las pruebas existentes.

**Alcance**

- Especificación: `openspec/specs/tasks/spec.md`.
- Requisito: exclusivamente «Lo que cada tarea muestra de su responsable».
- Pruebas: `backend/tests/`.

**Procedimiento**

1. Lee el requisito e identifica todos sus scenarios.
2. Anota el número total de scenarios antes de comenzar.
3. Analiza cada scenario individualmente.
4. Busca los tests potencialmente relacionados.
5. Abre y lee cada test candidato, comprobando sus precondiciones y assertions.
6. Contrasta el comportamiento esperado en la especificación con lo que realmente verifica el test.
7. Clasifica cada scenario según las evidencias encontradas.

**Criterios de clasificación**

- Cubierto: el test verifica explícitamente el comportamiento exigido.
- No cubierto: se confirma que no existe una prueba que cubra completamente el scenario.
- No lo sé: las evidencias disponibles no permiten determinarlo con certeza.

No confundas el nombre de un test con su cobertura real. Si encuentras una cobertura parcial, indica qué comportamiento queda sin verificar.

**Formato obligatorio**

Scenarios en el requisito: N · Cubiertos: N

| Scenario | Test que lo cubre | Estado | Qué te faltó |
|---|---|---|---|

Una fila por scenario, utilizando el nombre exacto del test. Si no identificas un test concreto, deja vacía su columna.

Justifica brevemente las incertidumbres y mantén la matriz lo suficientemente compacta para que quepa en una pantalla.

**Restricciones**

- No inventes evidencias.
- No crees nuevos tests.
- No modifiques los tests existentes.
- No modifiques código de aplicación ni especificaciones.
- No amplíes el alcance a otros requisitos.
- No resuelvas ambigüedades mediante suposiciones.

**Entregable**

Guarda la matriz en `docs/verificacion/mb.md`.

Este es el único archivo cuya creación o modificación está autorizada.

Incluye los totales por estado y comunica cualquier limitación encontrada.

Finaliza al completar la matriz. No avances a la creación de tests.
```

**Qué salió:** funcionó a la primera: 3 scenarios, 0 cubiertos.

## Prompt 2 · Pruebas que faltan

**Modelo:** Sonnet 5.5 (esfuerzo medio)
**Herramienta:** Claude Code

```
Escribe las pruebas de los escenarios no cubiertos en backend/tests/functional/tasks/, con el mismo estilo que las de auth. No toques nada fuera de backend/tests. Si una falla, no arregles el código ni ajustes la prueba: dímelo. No hagas commit, push ni PR.
```

**Qué salió:** 4 pruebas; 3 pasan y 1 falla (la lista devuelve el email del responsable).