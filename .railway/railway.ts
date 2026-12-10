// Declaración de FlowSync en Railway: un proyecto, dos servicios (`db` y `api`)
// y un volumen. Formato: https://docs.railway.com/infrastructure-as-code/reference
//
// El paquete `railway` está instalado en `.railway/` (su propio package.json),
// no en la raíz, que no tiene package.json a propósito.
//
// Ningún secreto se escribe aquí: lo que es `preserve()` se fija una vez en la
// plataforma y Railway conserva el valor que ya tenga.

import {
  defineRailway,
  github,
  image,
  preserve,
  project,
  service,
  volume,
} from "railway/iac";

// Repositorio desde el que se construye la API. Quien despliegue desde su fork
// cambia solo esta línea. La cuenta de Railway tiene que poder leerlo (su app
// de GitHub instalada con acceso al repositorio): el original,
// LIDR-academy/flowsync-ai4devs-fundacional, es privado, y contra él el apply
// falla al fijar el origen de `api`.
const REPO = "jhonjairoroa87/flowsync-ai4devs-202609-seniors-1";

export default defineRailway(() => {
  // Datos de PostgreSQL. Se monta en el servicio `db`. Región y tamaño, los
  // que Railway le dio al crearlo: sin declararlos, cada plan propone
  // ponerlos a nulo y lo marca como destructivo. Subir `sizeMB` es un
  // redimensionado sin pérdida; bajarlo o cambiar la región, no.
  const dbData = volume("db-data", {
    region: "iad",
    sizeMB: 500,
  });

  // La misma imagen que `compose.yaml` en local (PostgreSQL 17 con pgvector),
  // no la plantilla de Postgres de la plataforma, que va en otra versión mayor.
  const db = service("db", {
    source: image("pgvector/pgvector:pg17"),
    volumeMounts: {
      "/var/lib/postgresql/data": dbData,
    },
    env: {
      POSTGRES_USER: "flowsync",
      POSTGRES_DB: "flowsync",
      POSTGRES_PASSWORD: preserve(),
      // Un volumen recién creado no está vacío (trae `lost+found`) e `initdb`
      // se niega a inicializar un directorio con contenido: los datos van a una
      // subcarpeta del mismo volumen.
      PGDATA: "/var/lib/postgresql/data/pgdata",
    },
  });

  // La API de `backend/`, construida con su `Dockerfile`.
  const api = service("api", {
    source: github(REPO, {
      // Provisional: el Dockerfile aún no está en `main`. Volver a "main" en
      // cuanto se fusione pipeline-JR.
      branch: "pipeline-JR",
      rootDirectory: "backend",
    }),
    build: {
      builder: "DOCKERFILE",
    },
    healthcheck: "/",
    // Si las migraciones fallan, el despliegue no sigue y la versión anterior
    // continúa sirviendo.
    preDeploy: "node ace migration:run --force",
    env: {
      NODE_ENV: "production",
      PORT: "3333",
      HOST: "0.0.0.0",
      LOG_LEVEL: "info",
      SESSION_DRIVER: "cookie",

      // Red privada del proyecto: dominio interno de `db` y el puerto del
      // contenedor, no uno publicado.
      DB_HOST: db.env.RAILWAY_PRIVATE_DOMAIN,
      DB_PORT: "5432",
      // Referencias a las variables de `db`, no copias: si cambian allí,
      // cambian aquí.
      DB_USER: db.env.POSTGRES_USER,
      DB_DATABASE: db.env.POSTGRES_DB,
      DB_PASSWORD: db.env.POSTGRES_PASSWORD,

      APP_URL: preserve(),
      APP_KEY: preserve(),
    },
  });

  return project("flowsync", {
    resources: [db, api, dbData],
  });
});
