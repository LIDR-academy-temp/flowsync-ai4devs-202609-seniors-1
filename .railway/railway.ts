/**
 * FlowSync en Railway: un proyecto, dos servicios (`db` y `api`) y un volumen.
 *
 * Formato: `railway/iac` (ver https://docs.railway.com/infrastructure-as-code/reference
 * y `.railway/README.md`). El SDK está instalado en `.railway/` con su propio
 * `package.json`, porque la raíz del repositorio no tiene uno a propósito.
 *
 * Ningún secreto se escribe aquí: `POSTGRES_PASSWORD`, `APP_URL` y `APP_KEY` son
 * `preserve()`, es decir, «conserva el valor que ya tenga en Railway».
 */
import { defineRailway, github, image, preserve, project, service, volume } from 'railway/iac'

// Quien despliegue desde su fork cambia SOLO esta línea.
const REPOSITORIO = 'jhonjairoroa87/flowsync-ai4devs-202609-seniors-1'

export default defineRailway(() => {
  // -------------------------------------------------------------------------
  // db: PostgreSQL 17 con pgvector
  // -------------------------------------------------------------------------
  // La misma imagen que `compose.yaml` en local, no la plantilla de Postgres de
  // Railway (`postgres()`), que viene en otra versión mayor y sin pgvector.
  const datos = volume('db-data')

  const db = service('db', {
    source: image('pgvector/pgvector:pg17'),
    volumeMounts: {
      '/var/lib/postgresql/data': datos,
    },
    env: {
      // Los mismos valores que en local (compose.yaml).
      POSTGRES_USER: 'flowsync',
      POSTGRES_DB: 'flowsync',
      // Se fija en la plataforma y se conserva; nunca se escribe aquí.
      POSTGRES_PASSWORD: preserve(),
      // Un volumen de Railway trae `lost+found` en la raíz del punto de montaje,
      // e `initdb` se niega a inicializar un directorio que no está vacío. Los
      // datos van a una subcarpeta del volumen. En local no hace falta: el
      // volumen de Docker llega vacío.
      PGDATA: '/var/lib/postgresql/data/pgdata',
    },
  })

  // -------------------------------------------------------------------------
  // api: la API de backend/, construida con su Dockerfile
  // -------------------------------------------------------------------------
  const api = service('api', {
    source: github(REPOSITORIO, {
      branch: 'pipeline-JR-2',
      // Railway construye desde aquí y encuentra `backend/Dockerfile`.
      rootDirectory: 'backend',
    }),
    build: {
      builder: 'DOCKERFILE',
    },
    // `GET /` responde `{ hello: 'world' }` sin tocar la base.
    healthcheck: '/',
    // Corre antes de cada despliegue, con las variables del servicio y en la red
    // privada. Si sale con un código distinto de 0, Railway no arranca la versión
    // nueva y deja la anterior. `--force` porque con NODE_ENV=production Lucid se
    // niega a migrar sin él.
    preDeploy: 'node ace migration:run --force',
    env: {
      NODE_ENV: 'production',
      PORT: '3333',
      // `localhost` solo escucharía dentro del contenedor.
      HOST: '0.0.0.0',
      LOG_LEVEL: 'info',
      SESSION_DRIVER: 'cookie',

      // La base, por la red privada del proyecto.
      DB_HOST: db.env.RAILWAY_PRIVATE_DOMAIN,
      DB_PORT: '5432',
      // Referencias a las variables de `db`, no copias: si cambian allí, cambian aquí.
      DB_USER: db.env.POSTGRES_USER,
      DB_DATABASE: db.env.POSTGRES_DB,
      DB_PASSWORD: db.env.POSTGRES_PASSWORD,

      // Se fijan en la plataforma y se conservan.
      APP_URL: preserve(),
      APP_KEY: preserve(),
    },
  })

  return project('flowsync', {
    resources: [db, datos, api],
  })
})
