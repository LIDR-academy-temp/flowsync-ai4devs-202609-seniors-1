# Spec viva: cuentas y acceso

## Purpose

Describe lo que FlowSync hace hoy en el vertical de cuentas y acceso: registro, inicio de sesión, sesión y perfil, tanto en la API como en la pantalla. Es la verdad actual del sistema, no una propuesta de cambio.

## Requirements

### Requirement: Registro de cuenta por API

El sistema SHALL permitir crear una cuenta con una petición `POST /api/v1/auth/signup` que lleve nombre completo (puede ser nulo), email, contraseña y confirmación de contraseña, y SHALL responder con el usuario creado y un token de acceso.

#### Scenario: Registro correcto

- **WHEN** se envía una petición de registro con un email que nadie usa, una contraseña de entre 8 y 32 caracteres y una confirmación idéntica
- **THEN** la respuesta es satisfactoria y su contenido, envuelto en `data`, incluye `user` (con `id`, `fullName`, `email`, `createdAt`, `updatedAt` e `initials`) y `token`, y no incluye la contraseña

#### Scenario: Registro sin nombre

- **WHEN** se envía una petición de registro válida con `fullName` a `null`
- **THEN** la cuenta se crea con nombre nulo y la respuesta devuelve `fullName` a `null`

### Requirement: Validación del registro

El sistema SHALL rechazar con un error de validación (422, con la lista de errores por campo) los registros que incumplan las reglas de los datos, sin crear la cuenta.

#### Scenario: Email ya registrado

- **WHEN** se envía una petición de registro con un email que ya pertenece a otra cuenta
- **THEN** la respuesta es un 422 con un error sobre el campo `email` y no se crea ninguna cuenta nueva

#### Scenario: Email con formato inválido o demasiado largo

- **WHEN** se envía una petición de registro cuyo email no tiene formato de email o supera los 254 caracteres
- **THEN** la respuesta es un 422 con un error sobre el campo `email`

#### Scenario: Contraseña fuera de longitud

- **WHEN** se envía una petición de registro cuya contraseña tiene menos de 8 o más de 32 caracteres
- **THEN** la respuesta es un 422 con un error sobre el campo `password`

#### Scenario: Confirmación distinta

- **WHEN** se envía una petición de registro cuya confirmación de contraseña no es igual a la contraseña
- **THEN** la respuesta es un 422 con un error sobre el campo `passwordConfirmation`

#### Scenario: Campos ausentes

- **WHEN** se envía una petición de registro sin email, sin contraseña, sin confirmación o sin la clave del nombre
- **THEN** la respuesta es un 422 con un error de campo obligatorio sobre cada campo que falta

### Requirement: Inicio de sesión por API

El sistema SHALL permitir iniciar sesión con una petición `POST /api/v1/auth/login` que lleve email y contraseña, y SHALL responder con el usuario y un token de acceso nuevo.

#### Scenario: Credenciales correctas

- **WHEN** se envía una petición de login con el email y la contraseña de una cuenta existente
- **THEN** la respuesta es satisfactoria y su contenido, envuelto en `data`, incluye `user` y un `token` nuevo con el que se puede acceder a las rutas protegidas

#### Scenario: Credenciales incorrectas

- **WHEN** se envía una petición de login con un email que no existe o con una contraseña que no corresponde a la cuenta
- **THEN** la respuesta es un 400 de credenciales inválidas, sin token, y no distingue si falló el email o la contraseña

#### Scenario: Datos de login mal formados

- **WHEN** se envía una petición de login sin email o sin contraseña, o con un email que no tiene formato de email
- **THEN** la respuesta es un 422 con un error sobre el campo afectado

### Requirement: Varias sesiones simultáneas

El sistema SHALL emitir un token independiente en cada registro o inicio de sesión, de modo que una misma cuenta pueda tener varias sesiones abiertas a la vez.

#### Scenario: Dos logins de la misma cuenta

- **WHEN** una cuenta inicia sesión dos veces y recibe dos tokens
- **THEN** ambos tokens permiten consultar el perfil mientras no se cierre la sesión correspondiente

### Requirement: Consulta del perfil por API

El sistema SHALL devolver los datos del usuario autenticado en `GET /api/v1/account/profile` cuando la petición lleva un token de acceso válido en la cabecera `Authorization: Bearer`.

#### Scenario: Token válido

- **WHEN** se hace la petición de perfil con un token válido
- **THEN** la respuesta es satisfactoria y su contenido, envuelto en `data`, incluye `id`, `fullName`, `email`, `createdAt`, `updatedAt` e `initials` del usuario dueño del token

#### Scenario: Sin token o token inválido

- **WHEN** se hace la petición de perfil sin cabecera `Authorization`, con un token inventado o con un token ya revocado
- **THEN** la respuesta es un 401 en JSON

### Requirement: Iniciales del usuario

El sistema SHALL calcular las iniciales del usuario en mayúsculas y devolverlas en `initials` en toda respuesta que incluya al usuario.

#### Scenario: Nombre con dos o más palabras

- **WHEN** el usuario tiene el nombre completo «Ada Lovelace»
- **THEN** sus iniciales son «AL»; si el nombre tiene más de dos palabras, solo cuentan las dos primeras

#### Scenario: Nombre de una sola palabra

- **WHEN** el usuario tiene el nombre completo «Ada»
- **THEN** sus iniciales son «AD», las dos primeras letras de la palabra

#### Scenario: Sin nombre

- **WHEN** el usuario no tiene nombre y su email es «ada@ejemplo.com»
- **THEN** sus iniciales son «AD», las dos primeras letras de la parte del email anterior a la arroba

### Requirement: Cierre de sesión por API

El sistema SHALL revocar el token usado en `POST /api/v1/account/logout` y SHALL responder con el mensaje «Logged out successfully».

#### Scenario: Cierre con token válido

- **WHEN** se hace la petición de logout con un token válido
- **THEN** la respuesta es satisfactoria con el mensaje «Logged out successfully» y ese token deja de ser válido para consultar el perfil

#### Scenario: Otras sesiones no se ven afectadas

- **WHEN** una cuenta con dos tokens cierra sesión con uno de ellos
- **THEN** el otro token sigue siendo válido

#### Scenario: Cierre sin sesión

- **WHEN** se hace la petición de logout sin token o con un token inválido
- **THEN** la respuesta es un 401 en JSON

### Requirement: Todas las respuestas de la API son JSON

El sistema SHALL responder en JSON a las rutas de cuentas y acceso, incluidos los errores, aunque la petición no pida ese formato.

#### Scenario: Petición sin cabecera Accept

- **WHEN** se hace una petición sin indicar que acepta JSON y la petición falla
- **THEN** el cuerpo del error es JSON

### Requirement: Rutas públicas de la pantalla solo para visitantes

El sistema SHALL mostrar las pantallas de inicio de sesión (`/login`) y de registro (`/register`) solo a quien no tiene sesión, y SHALL redirigir a `/profile` a quien ya la tiene.

#### Scenario: Visitante abre el login o el registro

- **WHEN** una persona sin sesión abre `/login` o `/register`
- **THEN** ve la pantalla correspondiente

#### Scenario: Usuario con sesión abre el login o el registro

- **WHEN** una persona con sesión válida abre `/login` o `/register`
- **THEN** es redirigida a `/profile`

### Requirement: Perfil protegido en la pantalla

El sistema SHALL mostrar la pantalla de perfil (`/profile`) solo a quien tiene sesión válida, y SHALL llevar a `/login` a quien no la tiene.

#### Scenario: Visitante abre el perfil

- **WHEN** una persona sin sesión abre `/profile`
- **THEN** es redirigida a `/login`

#### Scenario: Dirección desconocida

- **WHEN** una persona abre una dirección que no existe en la aplicación
- **THEN** es redirigida a `/profile` y, si no tiene sesión, de ahí a `/login`

### Requirement: Pantalla de registro

El sistema SHALL ofrecer en `/register` un formulario titulado «Crea tu cuenta» con los campos «Nombre completo» (opcional), «Email», «Contraseña» (con la pista «Entre 8 y 32 caracteres.») y «Repite la contraseña», un botón «Crear cuenta» y un enlace «Inicia sesión» hacia `/login`.

#### Scenario: Registro correcto

- **WHEN** una persona sin sesión rellena email, contraseña y confirmación válidos y pulsa «Crear cuenta»
- **THEN** el botón muestra «Creando cuenta…» y queda desactivado mientras dura el envío, y al terminar la persona queda con sesión iniciada y ve su perfil

#### Scenario: Nombre en blanco

- **WHEN** una persona deja el nombre vacío o solo con espacios y completa el resto correctamente
- **THEN** la cuenta se crea sin nombre y el perfil muestra «Sin nombre»

#### Scenario: Contraseñas distintas

- **WHEN** una persona escribe una confirmación distinta de la contraseña y pulsa «Crear cuenta»
- **THEN** ve bajo «Repite la contraseña» el mensaje «Las contraseñas no coinciden.» y no se envía nada al servidor

#### Scenario: Email ya registrado

- **WHEN** una persona se registra con un email que ya tiene cuenta
- **THEN** ve bajo «Email» el mensaje «Ese email ya está registrado. Inicia sesión en su lugar.» y el botón vuelve a estar activo

#### Scenario: Errores de validación del servidor

- **WHEN** el servidor rechaza el registro por otros motivos de validación
- **THEN** cada error aparece en castellano bajo su campo (por ejemplo «Introduce una dirección de email válida.», «la contraseña debe tener al menos 8 caracteres.» o «Falta rellenar el email.»)

### Requirement: Pantalla de inicio de sesión

El sistema SHALL ofrecer en `/login` un formulario titulado «Inicia sesión» con los campos «Email» y «Contraseña», un botón «Entrar» y un enlace «Crea una» hacia `/register`.

#### Scenario: Login correcto

- **WHEN** una persona introduce credenciales correctas y pulsa «Entrar»
- **THEN** el botón muestra «Entrando…» y queda desactivado mientras dura el envío, y al terminar la persona queda con sesión iniciada y ve su perfil

#### Scenario: Credenciales incorrectas

- **WHEN** una persona introduce un email o una contraseña que no son correctos
- **THEN** ve un aviso destacado en la parte superior del formulario con el texto «El email o la contraseña no son correctos.» y el botón vuelve a estar activo

#### Scenario: Campos sin rellenar

- **WHEN** una persona pulsa «Entrar» con algún campo vacío
- **THEN** el servidor rechaza el envío y ve bajo el campo afectado un mensaje como «Falta rellenar el email.»

#### Scenario: Servidor inalcanzable

- **WHEN** una persona intenta registrarse o iniciar sesión y el servidor no responde
- **THEN** ve el aviso «No se pudo conectar con el servidor. Comprueba que el backend está arrancado.»

### Requirement: Pantalla de perfil

El sistema SHALL mostrar en `/profile` las iniciales, el nombre (o «Sin nombre»), el email y la fecha de alta («Miembro desde», en formato largo en castellano) del usuario con sesión, y un botón «Cerrar sesión».

#### Scenario: Usuario con nombre

- **WHEN** una persona con nombre «Ada Lovelace» y email «ada@ejemplo.com» abre su perfil
- **THEN** ve el círculo con «AL», el nombre «Ada Lovelace», el email y la fecha de alta con el formato «18 de diciembre de 2026»

#### Scenario: Usuario sin nombre

- **WHEN** una persona sin nombre abre su perfil
- **THEN** ve «Sin nombre» como título, sus iniciales sacadas del email y su email debajo

### Requirement: Cierre de sesión en la pantalla

El sistema SHALL cerrar la sesión al pulsar «Cerrar sesión» y llevar a la persona a `/login`, aunque el servidor no pueda confirmar la revocación.

#### Scenario: Cierre normal

- **WHEN** una persona con sesión pulsa «Cerrar sesión»
- **THEN** el botón muestra «Cerrando sesión…» y queda desactivado, la sesión se cierra y la persona ve `/login`

#### Scenario: Servidor caído al cerrar

- **WHEN** una persona pulsa «Cerrar sesión» y el servidor no responde o ya no reconoce su token
- **THEN** la sesión se cierra igualmente en el navegador y la persona ve `/login`

### Requirement: Persistencia y restauración de la sesión

El sistema SHALL conservar la sesión en el navegador entre recargas y SHALL comprobar con el servidor que sigue siendo válida antes de darla por buena.

#### Scenario: Recarga con sesión válida

- **WHEN** una persona con sesión recarga la página o abre una pestaña nueva
- **THEN** ve brevemente un indicador de carga («Cargando…» para lectores de pantalla) y después la página que pidió, sin pasar por `/login`

#### Scenario: Sesión caducada o revocada

- **WHEN** una persona abre la aplicación con una sesión guardada que el servidor rechaza
- **THEN** la sesión guardada se descarta, la persona llega a `/login` y ve el aviso «Tu sesión ha caducado. Vuelve a iniciar sesión.»

#### Scenario: Servidor caído al restaurar

- **WHEN** una persona abre la aplicación con una sesión guardada y el servidor no responde o falla
- **THEN** llega a `/login` con un aviso que explica el fallo y la sesión guardada se conserva, de modo que al volver el servidor basta con recargar para entrar sin volver a escribir credenciales

#### Scenario: Aviso de sesión perdida

- **WHEN** la persona inicia sesión de nuevo o cierra sesión a propósito
- **THEN** el aviso de sesión perdida desaparece

---

## Parte B

### 1. Requisitos escritos y comprobados

- Requisitos que escribió el agente: 15
- Requisitos que comprobé yo abriendo el código: 1

### 2. Incoherencias que aparecieron al escribirla

- La longitud de contraseña de 8 a 32 caracteres se exige en el registro y en su confirmación, pero el inicio de sesión acepta cualquier longitud (reglas de validación de usuario).
- El cierre de sesión responde «Logged out successfully» aunque no haya un token que revocar: solo borra el token si existe, pero el mensaje sale siempre (controlador de cierre de sesión).

### 3. Lo que no supe decidir si era un bug o el contrato

- El nombre es obligatorio como clave en el registro, pero admite el valor vacío y no tiene longitud mínima ni máxima. Una lectura: es el contrato, el nombre es opcional de hecho. La otra: es un descuido, el nombre debería exigirse.
- No supe si los tokens de sesión caducan solos. Leyendo el código de las rutas no se ve, y solo se sabría esperando o mirando la configuración.
