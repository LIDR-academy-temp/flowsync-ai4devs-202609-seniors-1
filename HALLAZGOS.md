# Hallazgos



## 1. Cuántas trazas y dónde se fue el tiempo

Cuántas trazas distintas llegaron (`docker compose logs observability | grep "Trace ID" | sort -u | wc -l`)
y qué tramo consumió más tiempo en la más lenta, con los datos que anotaste. Si no llegó ninguna, dilo.

- 21 trazas de `flowsync-api` en Tempo (el `grep "Trace ID"` de los logs da 0: el colector no los vuelca a su log); la más lenta, `POST /api/v1/auth/login` con 1172,1 ms, se fue casi entera en el tramo HTTP/aplicación: la consulta a base de datos (`select flowsync.users`) solo duró 17,2 ms y empezó a los 973 ms.

## 2. Qué cambiaste para que llegaran


- La configuración de OTel funcionó a la primera (nada que corregir en `bin/server.ts`, `.env` ni `compose.yaml`); no se veían porque la búsqueda `service.name = flowsync-api` no es TraceQL válido (es `{ resource.service.name = "flowsync-api" }`) y porque `make start` no arrancaba: Windows reservaba los puertos 54410/54411 de las bases, y se arregló reiniciando WinNAT.

## 3. Tu presupuesto de error


- 200 peticiones malas sobre 20.000 supuestas en 28 días (el 1 %, unas 7 al día); me parece mucho para un equipo pequeño, que notaría un error o una espera de medio segundo en uno de cada cien clics, aunque sirve como primer objetivo hasta medir el tráfico real.
