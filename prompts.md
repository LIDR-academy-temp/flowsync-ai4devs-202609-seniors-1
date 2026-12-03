# Prompts

Aquí van **todos los prompts que lanzaste** para hacer el ejercicio, en el orden en que los
lanzaste, con el modelo y la herramienta de cada uno.

Esto no es papeleo. Lo que se revisa es **cómo pediste las cosas**, no solo lo que salió: un
resultado flojo con un prompt bueno y un resultado flojo con un prompt vago necesitan feedback
distinto, y sin este archivo no se distinguen.

## Cómo rellenarlo

- Un apartado `## Prompt N` por cada prompt.
- **Pega el prompt tal cual lo lanzaste**, dentro del bloque de código, aunque ocupe diez líneas
  y aunque tenga faltas. No lo reescribas para que quede bien: el que arreglaste mentalmente
  después no es el que lanzaste.
- Incluye también los que **no funcionaron**. Suelen ser los más útiles de leer.
- `Modelo` y `Herramienta` en todos. Si cambiaste de una a otra a mitad, se nota aquí.

Borra el ejemplo de abajo cuando escribas el primero.

---

## Prompt 1

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
 Crea un componente de barra de progreso para la aplicación.
```

**Qué salió:** funcionó a la primera

```
He añadido el componente de barra de progreso en `frontend/src/components/ui/progress.tsx`. Lo traje con `npx shadcn@latest add progress`, que es como pide CLAUDE.md. `npm run build` pasa, oxlint no da avisos y Prettier ya lo ha formateado. No lo he probado en el navegador.

- **Uso:** `<Progress value={60} />`, con `value` de 0 a 100. Acepta `className` para cambiar tamaño o color. Usa Radix, así que ya lleva los atributos de accesibilidad de una barra de progreso.
- **Corrección a lo que generó la CLI:** el fichero venía con `import { cn } from "cn"` y la CLI había instalado el paquete `cn` de npm, que es otro paquete sin relación. Revertí `package.json` y `package-lock.json` y cambié el import a `@/lib/utils`, como en el resto de `ui/`. El único cambio sin commitear es el fichero nuevo.
- **Uso en la app:** no lo he conectado a ninguna pantalla, porque no dijiste dónde. Una opción sería mostrar en `task-filter.tsx` las tareas hechas sobre el total. Dime si quieres que lo ponga ahí o en otro sitio.
- **Rama y commit:** sigo en `interfaz-mtg` y no he hecho commit. Cuando quieras lo cierro con `/commit`.
```


---

## Prompt 2

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
He visto que lo has montado en src/components/ui/ correctamente, pero me parece que no has utilizado nada de src/index.css, tampoco veo que hayas reaprovechado ninguna pieza que ya existiera. No hagas nada, sólo confirma si lo que te digo es correcto.
```

**Qué salió:** No tengo un conocimiento muy avanzado de React y para las preguntas del enunciado he querido confirmar lo que he visto. 

```
Solo en parte.

- **`src/index.css`: no es correcto del todo.** No edité `index.css` ni toqué ningún token. Pero el componente sí los usa de forma indirecta. `bg-primary` y `bg-primary/20` salen de `--color-primary`, que se define en `index.css:17` y toma su valor de `--primary` (líneas 39 y 60, tema claro y oscuro). Por eso la barra sigue el tema sin que yo añada nada. Es lo que hace la plantilla de shadcn. No le puse un color propio ni un token nuevo, así que si esperabas uno específico para el progreso, no existe.
- **Reaprovechar piezas existentes: correcto en lo que importa.** Reutilicé `cn` de `@/lib/utils`, el mismo que usan los otros componentes de `ui/`. Y usé la dependencia `radix-ui` que ya estaba instalada. No reutilicé ningún componente propio que ya hiciera de barra de progreso, porque no vi ninguno.
- **Qué no he comprobado.** No he abierto `profile-page.tsx` ni `tasks-page.tsx`. `grep` los encuentra por `progress` o `bg-primary`, pero no sé si hay una barra improvisada ahí. Si la hay, convendría sustituirla por el componente nuevo. No he cambiado nada en esta respuesta.
```


---

## Prompt 3

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Ahora monta las dos piezas siguientes:
- Un hook que avise cuando se escriba un color a pelo en frontend/src/. Vive en .claude/hooks/, se registra en .claude/settings.json, y tienes un modelo ya escrito al lado: .claude/hooks/migracion-con-vuelta.sh, que hace exactamente esta forma de trabajo sobre otra cosa. Avisa, no bloquea, y frontend/src/index.css queda fuera, porque es la capa donde el valor literal sí se escribe.
- Una regla en el CLAUDE.md del repositorio que diga de dónde sale una pieza de interfaz nueva. Eso un script no lo puede comprobar, y por eso va escrito donde el agente lo lee en vez de en un guardarraíl.
```

**Qué salió:** Ha indicado que no estaba el hook de orígen, pero se ha basado en otro y lo he revisado y parece bien creado

```
He creado el hook y la regla del `CLAUDE.md`. Probé el hook con cinco entradas simuladas, pero no en una sesión real. No he hecho commit.

**Un aviso antes de nada:** `.claude/hooks/migracion-con-vuelta.sh` no existe. No está en la rama actual, ni en ninguna otra, ni en el historial. Tomé como modelo `sin-borrar-datos.sh` y el hook de Prettier que ya hay en `settings.json`. Si ese fichero está en otro sitio, dime dónde y lo comparo.

**El hook, `.claude/hooks/color-a-pelo.sh`**
- Es un `PostToolUse` sobre `Write|Edit`, registrado en `.claude/settings.json` junto al de Prettier.
- Avisa y sale siempre con 0. El aviso llega al agente como contexto, con el nombre del fichero, las líneas con el color y la indicación de usar un token de `index.css`.
- Solo mira lo que se escribe en `frontend/src/` y solo el texto nuevo, así que no reprocha lo que ya estaba. `frontend/src/index.css` queda fuera.
- Detecta tres cosas: hexadecimales (`#fff`, `#1a2b3c`), funciones de color (`rgb(`, `hsl(`, `oklch(`…) y clases de Tailwind con paleta (`bg-red-500`) o `white`/`black` (`text-white`).
- Las clases de Tailwind con paleta no me las pediste. Las incluí porque en un proyecto con Tailwind son la forma habitual de poner un color a pelo. Si no las quieres, es quitar una línea del `grep`.
- Los casos que probé:
  - Avisa con un hex o `bg-red-500` en `.tsx`.
  - Avisa con `rgb(` en un `Edit`.
  - Calla con `index.css`.
  - Calla con tokens y un `href="#main"`.
  - Calla con ficheros fuera de `src/`.
- Es una red, no un candado, y la cabecera del script lo dice. No ve un color armado en dos cadenas, ni lo que entra por fuera de `Write`/`Edit`, como `sed` o la CLI de shadcn.

**La regla, en "Reglas de proceso" de `CLAUDE.md`**
- Dice de dónde sale una pieza nueva, por orden: primero lo que ya hay en `src/components/`, después shadcn con la CLI y solo al final un componente propio con `cn` y el tema.
- Los colores son siempre tokens de `index.css`, y si falta uno se añade ahí.
- Incluye el fallo que acabamos de ver: la CLI generó `import { cn } from "cn"` e instaló un paquete ajeno. Pide revisar el diff tras traer un componente.

`progress.tsx` también sigue sin commitear. ¿Hago los commits por separado, uno para el componente y otro para el hook con la regla?
```


---

## Prompt 4

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Volviendo a una pregunta anterior, entiendo que sería más correcto poner el --color-primary en vez de bajar al bg-primary, ¿no es así? (no hagas nada, sólo responde)
```

**Qué salió:** Estaba escribiendo hallazgos y veo que no he entendido bien lo del prompt 2, vuelvo a preguntar. Y sí, efectivamente, he visto que también button.tsx utiliza estas clases.

```
No, lo correcto en un componente es la clase de utilidad (`bg-primary`). Lo que dices es válido solo en casos concretos.

- **Las dos capas hacen cosas distintas.** `--color-primary` (`index.css:17`) es el token del tema en Tailwind v4. Su trabajo es hacer que existan `bg-primary`, `text-primary`, `border-primary` y `bg-primary/20`, con opacidad incluida. Esas clases son la forma de usar el token, no una capa por debajo. `--primary` (líneas 39 y 60) es el valor real, uno para el tema claro y otro para el oscuro.
- **En un componente se usa la clase.** Es lo que hacen `button.tsx` y `progress.tsx`, y lo que describe la regla que acabo de escribir en `CLAUDE.md`. Si escribiera `style={{ background: 'var(--color-primary)' }}`, funcionaría y seguiría el tema, pero sería ruido. Perdería además las variantes, como `hover:`, `dark:` o `/20`.
- **La variable directa solo tiene sentido donde no hay clase.** Por ejemplo, en un `style` inline, en un atributo SVG que no sea `fill` o `stroke`, en una librería de gráficos o en un canvas. Ahí se usa `var(--color-primary)` y no un hex.
- **El hook no se queja de ninguna de las dos formas.** No marca `bg-primary` ni `var(--color-primary)`. Solo avisa de literales, que es lo que se quería evitar.

Yo no bajé a nada. Usé `bg-primary`, la clase que ya usan los demás componentes, y esa clase se apoya en el token.
```


---

## Prompt 5

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Cambia el color de la barra a azul
```

**Qué salió:** Creo que me equivoqué aquí, le hubiese tenido que pedir un azul fijo como en el enunciado. Pido que desahaga el último cambio y lo vuelvo a probar indicandólo explícitamente

```
La barra ahora es azul. `npm run build` pasa y el CSS generado trae `.bg-progress` y `.bg-progress/20`. No la he visto en el navegador.

Seguí la regla que acabamos de escribir: el azul es un token, no un literal en el componente.

- **`frontend/src/index.css`:** añadí `--progress` con un azul distinto para cada tema. En claro es `oklch(0.546 0.245 262.881)`, el azul-600 de Tailwind. En oscuro es `oklch(0.623 0.214 259.815)`, el azul-500, un poco más claro para que se vea sobre fondo oscuro. También añadí `--color-progress` en `@theme inline`, que es lo que crea la clase `bg-progress`.
- **`frontend/src/components/ui/progress.tsx`:** cambié `bg-primary` por `bg-progress` en el indicador y `bg-primary/20` por `bg-progress/20` en el carril, así la pista sigue siendo la versión suave del mismo azul.

Edité `progress.tsx` a mano, aunque `CLAUDE.md` dice que los ficheros de `ui/` no se editan. Aquí no había otra opción, porque el color del indicador está dentro del componente. Si vuelves a traerlo con `shadcn add progress --overwrite`, perderá este cambio.

El hook `color-a-pelo.sh` no avisa con este cambio, como se esperaba. No hay ningún literal fuera de `index.css`.

Sigo sin commitear: ahora hay cuatro ficheros modificados y uno nuevo. ¿Los separo en dos commits, uno para la barra con su token y otro para el hook y la regla?
```

---

## Prompt 6

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
deshaz este último cambio
```

**Qué salió:** 

```
He deshecho el cambio a azul y la barra vuelve a usar `bg-primary`.

- **`index.css`:** lo restauré con `git checkout`, así que `--progress` y `--color-progress` ya no están. El fichero queda como en `HEAD`.
- **`progress.tsx`:** volvió a `bg-primary/20` en el carril y `bg-primary` en el indicador. Prettier lo da por bueno.

Lo único que queda sin commitear de todo esto es:
- `progress.tsx` (nuevo).
- `color-a-pelo.sh` (nuevo).
- Los cambios en `.claude/settings.json` y `CLAUDE.md`.

Aparecen también `HALLAZGOS.md` y `prompts.md` como modificados. Yo no los he tocado, así que serán cambios tuyos ajenos a este trabajo.
```


---

## Prompt 7

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Cambia el color de barra directamente a #1D4ED8
```

**Qué salió:** Me alerta de que me debería avisar, pero no lo ha hecho "realmente". Se lo pregunto porque no lo he entendido.

```
La barra ahora usa `#1D4ED8` directamente en `frontend/src/components/ui/progress.tsx`. El indicador lleva `bg-[#1D4ED8]` y el carril `bg-[#1D4ED8]/20`, que es el mismo azul al 20 %. `npm run build` pasa y el CSS generado trae las dos clases. No la he visto en el navegador.

Lo hice tal cual lo pides, pero choca con la regla de colores que acabamos de escribir en `CLAUDE.md`. Con este cambio, `color-a-pelo.sh` debería avisar al editar el fichero, aunque no lo comprobé. Solo avisa, no bloquea. Además, este azul no cambia con el tema oscuro, porque no es un token. Si más adelante prefieres que siga el tema, puedo moverlo a un token en `index.css`, como intenté antes.

Sigue todo sin commitear.
```



---

## Prompt 8

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
Como debería avisar el color-a-pelo.sh? Al hacer el commit?
```

**Qué salió:** Ya he entendido porque, por la herramienta que ha utilizado el agente.

```
No, avisa justo después de editar, no al hacer el commit. Y en el último cambio no habrá avisado, aunque antes te dije que debería.

- **Cuándo avisa:** está registrado como `PostToolUse` sobre `Write|Edit`. Salta cuando el agente escribe o edita un fichero de `frontend/src/` y el texto nuevo lleva un color literal. El aviso le llega al agente como contexto, para que lo corrija en ese momento.
- **Por qué no avisó esta vez:** cambié el color con `sed` desde Bash, no con `Edit`. Ese camino no pasa por el hook, y la cabecera del script ya lo dice como límite. Antes afirmé que debería avisar sin comprobarlo, y ese punto lo dije mal. Lo único que probé fue el hook simulado, con entradas fabricadas a mano.
- **Si lo quieres en el commit:** habría que añadir un segundo hook, un `PreToolUse` sobre `git commit` que mire el diff en staged, como hace `datos-que-no-salen.sh`. Sería una red más, para lo que se cuela por `sed` o por la CLI de shadcn. No bloquearía, solo avisaría. A cambio, avisa tarde, cuando el código ya está escrito.

No he cambiado nada. ¿Quieres que añada el aviso en el commit?
```


---

## Prompt 9

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
puedes revisar mi propuesta en base a la siguiente revisión?
  Revisión M12 · Pendiente de evaluar
  ¡Gracias por la entrega y por contar tu proceso con tanta claridad! Todavía no puedo evaluarla porque el código no está en la rama interfaz-mtg.

  Qué falta
  frontend/src/components/ui/progress.tsx y la barra montada en la pantalla de tareas. En tus prompts aparecen como creados pero "sin commitear".
  El hook (lo nombras color-a-pelo.sh) en .claude/hooks/ y su registro en .claude/settings.json.
  La regla en CLAUDE.md.
  Cómo completarlo
  Comprueba con git status que esos archivos siguen en tu copia local.
  Haz commit y push a interfaz-mtg; el PR se actualizará solo.
  Cuando esté, vuelve a contrastar HALLAZGOS.md con el código final: en el punto 1 conviene incluir las cifras antes/después (piezas 5→?, valores con nombre y colores a pelo).
  Un detalle positivo: ya tienes bien identificado que el hook no avisa de lo que hace el agente por Bash. Cuéntalo en el punto 3 con el ejemplo real.
  Cuando lo subas, lo reviso con calma.
  ```

**Qué salió:** Funcionó tal y como esperaba

````
Tu revisor tiene razón en todo. Además he encontrado un error en `HALLAZGOS.md` que el revisor todavía no ha visto, porque no tenía el código.

## 1. El código está en local y sin commitear (confirmado)

`git status` en `interfaz-mtg`:
- **Sin seguimiento en git:** `.claude/hooks/color-a-pelo.sh` y `frontend/src/components/ui/progress.tsx`
- **Modificados:** `.claude/settings.json` (registra el hook) y `CLAUDE.md` (la regla)

Los cuatro están bien y completos. Solo falta hacer commit y push.

## 2. Falta montar la barra en la pantalla de tareas

`Progress` no se importa en ninguna página. En el prompt 1 el agente te ofreció ponerla en `task-filter.tsx` (tareas hechas sobre el total) y no se llegó a hacer. El revisor la pide montada en la pantalla de tareas, así que hay que conectarla a `tasks-page.tsx` o a `task-filter.tsx`.

## 3. El punto 1 de `HALLAZGOS.md` ya no coincide con el código

Dice "antes no había ningún color a pelo, ahora tampoco", pero eso era cierto antes del prompt 7. El código actual tiene:

```
progress.tsx:14  bg-[#1D4ED8]/20
progress.tsx:21  bg-[#1D4ED8]
```

Las cifras que te pide el revisor, contadas sobre `frontend/src/` sin `index.css`:

|                               | Antes (HEAD)                                                      | Ahora                                                         |
| ----------------------------- | ----------------------------------------------------------------- | ------------------------------------------------------------- |
| Piezas en `components/ui/`    | 5                                                                 | 6 (dentro del catálogo)                                       |
| Colores a pelo                | 1 (`text-white` en `button.tsx`, viene de la plantilla de shadcn) | 3 (ese más los dos `#1D4ED8`)                                 |
| Tokens con nombre en la barra | —                                                                 | 0 (antes del prompt 7 eran 2: `bg-primary` y `bg-primary/20`) |

También hay que corregir la ruta: no es `frontend/src/ui`, es `frontend/src/components/ui/`.

## 4. El punto 3 necesita el ejemplo real

Ya lo tienes en los prompts 7 y 8. El agente puso `#1D4ED8` con `sed` desde Bash, no con `Edit`. El hook solo escucha `PostToolUse` sobre `Write|Edit`, así que no saltó, y el agente llegó a decir que "debería avisar" sin comprobarlo.

He comprobado que, si el mismo texto pasa por `Edit`, el hook sí avisa: simulé la entrada con `bg-[#1D4ED8]` y devuelve el aviso. El patrón detecta el color; lo que falla es el camino por el que entró. Contarlo así hace el punto mucho más concreto.

## 5. Un detalle menor en `prompts.md`

En el prompt 3, el campo "Qué salió" todavía tiene el texto de ejemplo de la plantilla ("funcionó a la primera / tuve que insistir…").

## Siguiente paso

Puedo hacer yo el commit y el push de los cuatro ficheros y montar la barra en la pantalla de tareas. Los textos de `HALLAZGOS.md` te recomiendo escribirlos tú, porque se evalúan con tus palabras. Antes de montar la barra necesito que me digas una cosa: ¿la dejo con `#1D4ED8`, como pide el enunciado, o la vuelvo a pasar a token?
````



---

## Prompt 10

**Modelo:** Sonnet 5.5 Medium
**Herramienta:** Claude Code

```
sí, déjala con #1D4ED8, móntala y haz commit y push
```

**Qué salió:** Me ha montado la progress porque es lo que se pedía, aunque no se ha montado en el momento esperado, se ha hecho después de la revisión.

```
La barra ya está en la pantalla de tareas y todo está commiteado y subido a `interfaz-mtg` (commit `43b2c05`). El PR se actualizará solo. `npm run build` y `npm run lint` pasan, pero no he abierto la pantalla en el navegador.

**El commit lleva:**
- `progress.tsx` con el azul fijo `bg-[#1D4ED8]`, como pide el enunciado.
- La barra montada en `tasks-page.tsx`, bajo el título, con el texto "Avance del equipo · X de Y hechas". Muestra las tareas hechas sobre el total con cualquier filtro, y se recalcula al crear una tarea o al cambiar un estado. Tiene sus propias consultas a la API porque la lista visible deja fuera las hechas.
- El hook `color-a-pelo.sh` y su registro en `.claude/settings.json`.
- La regla en `CLAUDE.md`.

**Te falta a ti `HALLAZGOS.md`**, que se evalúa con tus palabras:
- **Punto 1:** corrige la ruta a `frontend/src/components/ui/` y pon las cifras. Las piezas del catálogo pasan de 5 a 6. Los colores a pelo pasan de 1 a 3: el `text-white` que ya traía `button.tsx` más los dos `#1D4ED8`. Los valores con nombre en la barra pasan de 2 (`bg-primary` y `bg-primary/20`) a 0.
- **Punto 3:** cuenta el ejemplo real de los prompts 7 y 8. El agente metió el `#1D4ED8` con `sed` desde Bash, y el hook, que solo escucha `Write|Edit`, no lo vio. En este turno ha vuelto a pasar lo mismo: he montado la barra con un script de Python desde Bash, así que el hook tampoco se ejecutó. Aquí no había ningún color que cazar, pero el ejemplo sirve igual.
```


