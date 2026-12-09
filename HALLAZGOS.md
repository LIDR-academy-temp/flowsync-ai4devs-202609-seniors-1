# Hallazgos

Aquí van **las tres líneas** del ejercicio «empaqueta la API y escribe su pipeline», una por cada
punto de abajo. Una línea por punto, con tus palabras y con lo que mediste, no con lo que suponías.

## 1. Lo que pesa la imagen y lo que tuvo que declarar el Dockerfile

Cuánto pesa tu imagen (`docker images flowsync-api:local`) y una cosa concreta que el Dockerfile
tuvo que escribir y que tu máquina daba por hecha.

- La imagen pesa 388 MB en disco (81,5 MB comprimida, `docker images flowsync-api:local`), de los que 167 MB son Node sobre Alpine y 124 MB las dependencias de producción; mi `build/` son 1,18 MB. Lo que el Dockerfile tuvo que escribir y mi máquina daba por hecho: la versión de Node (24 en las dos etapas), que la API se compila antes (`npm run build`) y se ejecuta desde `build/`, que las dependencias de producción se reinstalan dentro de la imagen (`npm ci --omit=dev`) y que el proceso corre como `node` en un `/app` de root, sin permiso de escritura (al arrancar da un `EACCES` al generar `/app/.adonisjs/server/routes.d.ts`; no tumba el servidor).

## 2. Lo que reclamó el contenedor al arrancar sin variables

La lista literal de variables que pidió el contenedor, cuántas son, y cuáles son secreto y cuáles
configuración. Compárala con tu `backend/.env`.

- Sin variables, el contenedor no arranca y reclama 12: `NODE_ENV`, `PORT`, `HOST`, `LOG_LEVEL`, `APP_KEY`, `APP_URL`, `SESSION_DRIVER`, `DB_HOST`, `DB_PORT`, `DB_USER`, `DB_PASSWORD`, `DB_DATABASE`. Secretos (si salieran en un registro público alguien podría entrar o firmar sesiones): `APP_KEY` y `DB_PASSWORD`; configuración: las otras diez (`DB_USER` y `DB_DATABASE` identifican la base, pero sin la contraseña no dan acceso). Mi `backend/.env` tiene 14: `TZ` y `DB_RO_PASSWORD` no las pidió el contenedor, pero `DB_RO_PASSWORD` (secreto: contraseña de solo lectura de la base) entra igualmente en él por `--env-file`.

## 3. Lo que NO comprueba tu pipeline

Cosas concretas que ninguno de los cinco trabajos afirma, los choques que apuntaste y de qué
dudaste o qué no pudiste comprobar.

- Lo único que he podido comprobar es que los workflows son válidos: `make ci-lint` sale limpio (código 0) sobre los cuatro y los tres SHA de `ci.yml` coinciden con su etiqueta al resolverlos por red; el pipeline en sí no se ha ejecutado nunca en GitHub y no sé si llegará a correr sobre el PR. Lo que no afirma ninguno de los cinco trabajos: `test` solo prueba el backend (nada de interfaz, `openapi:check`, lint ni tipos) y contra la base de pruebas, no contra la de desarrollo; `image` solo prueba que la imagen se construye, no que arranque con sus 12 variables ni que llegue a la base (en local `/` respondió `{"hello":"world"}`, pero eso no demuestra que llegue a la base y `host.docker.internal` sigue sin comprobar); `lint-workflows` no sabe si existe `RAILWAY_TOKEN` ni si un SHA sigue siendo el de su etiqueta; y `infra-plan` e `infra-apply` no se han ejecutado jamás (no hay `.railway/` ni token): si el PR no toca `.railway/` salen en verde sin hacer nada, la acción de Railway instala `@railway/cli@latest` y usa por dentro `setup-node@v4`, `upload-artifact@v4` y `github-script@v7` por etiqueta, no por SHA, y `infra-apply` aplica incluso lo destructivo, con la fusión del PR como única confirmación y sin esperar a `test`. Choques que apunto sin arreglar: `make test` arrastra `make db-up`, que levanta con compose la base de pruebas en el 54411, el mismo puerto del servicio de Postgres del trabajo `test`, así que espero un «port is already allocated» en CI (lo dejé así a propósito y no lo he visto fallar); mis acciones van con SHA completo y las de los workflows que ya había con etiquetas (`@v7`, `@v4`, `@v1`, `@v18`); y `DB_RO_PASSWORD`, que la aplicación no pide, llega igualmente al contenedor por `--env-file`. Me quedan dos dudas: que el recuento del resumen dependa del formato de la última línea de Japa (`Tests  69 passed (69)`), y que el filtro de `.railway/` consulte los ficheros del PR por la API de GitHub en lugar de comparar con `git diff`, que tampoco he probado.
